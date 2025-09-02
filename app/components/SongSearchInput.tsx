"use client";
import { useState, useEffect, useRef } from "react";

export interface SearchResult {
  id: string;
  title: string;
  artist: string;
  thumbnail?: string;
  url: string;
  provider: "YOUTUBE" | "APPLE_MUSIC";
}

interface SongSearchInputProps {
  value: string;
  onChange: (value: string) => void;
  placeholder?: string;
  onSelect?: (result: SearchResult) => void;
}

export default function SongSearchInput({ value, onChange, placeholder = "Search for a song or paste URL", onSelect }: SongSearchInputProps) {
  const [isSearching, setIsSearching] = useState(false);
  const [searchResults, setSearchResults] = useState<SearchResult[]>([]);
  const [showDropdown, setShowDropdown] = useState(false);
  const searchTimeoutRef = useRef<NodeJS.Timeout | undefined>(undefined);
  const dropdownRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    function handleClickOutside(event: MouseEvent) {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target as Node)) {
        setShowDropdown(false);
      }
    }
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  useEffect(() => {
    if (searchTimeoutRef.current) {
      clearTimeout(searchTimeoutRef.current);
    }

    if (value.trim().length < 3) {
      setSearchResults([]);
      setShowDropdown(false);
      return;
    }

    // If it looks like a URL, don't search
    if (value.includes("http") || value.includes("youtube.com") || value.includes("music.apple.com")) {
      setSearchResults([]);
      setShowDropdown(false);
      return;
    }

    searchTimeoutRef.current = setTimeout(async () => {
      setIsSearching(true);
      try {
        const [youtubeResponse, appleResponse] = await Promise.allSettled([
          fetch(`/api/search/youtube?q=${encodeURIComponent(value)}`),
          fetch(`/api/search/apple-music?q=${encodeURIComponent(value)}`)
        ]);

        const results: SearchResult[] = [];

        if (youtubeResponse.status === "fulfilled" && youtubeResponse.value.ok) {
          const youtubeData = await youtubeResponse.value.json();
          results.push(...(youtubeData.results || []));
        }

        if (appleResponse.status === "fulfilled" && appleResponse.value.ok) {
          const appleData = await appleResponse.value.json();
          results.push(...(appleData.results || []));
        }

        setSearchResults(results);
        setShowDropdown(results.length > 0);
      } catch (error) {
        console.error("Search error:", error);
        setSearchResults([]);
        setShowDropdown(false);
      } finally {
        setIsSearching(false);
      }
    }, 300);

    return () => {
      if (searchTimeoutRef.current) {
        clearTimeout(searchTimeoutRef.current);
      }
    };
  }, [value]);

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    onChange(e.target.value);
  };

  const handleSelectResult = (result: SearchResult) => {
    onChange(result.url);
    setShowDropdown(false);
    setSearchResults([]);
    onSelect?.(result);
  };

  return (
    <div className="search-input-container" ref={dropdownRef}>
      <input
        type="text"
        value={value}
        onChange={handleInputChange}
        placeholder={placeholder}
        required
        className="search-input"
      />
      {isSearching && <div className="search-loading">Searching...</div>}
      
      {showDropdown && searchResults.length > 0 && (
        <div className="search-dropdown">
          {searchResults.map((result) => (
            <div
              key={`${result.provider}-${result.id}`}
              className="search-result-item"
              onClick={() => handleSelectResult(result)}
            >
              <div className="result-content">
                {result.thumbnail && (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img 
                    src={result.thumbnail} 
                    alt={result.title}
                    className="result-thumbnail"
                  />
                )}
                <div className="result-text">
                  <div className="result-title">{result.title}</div>
                  <div className="result-artist">{result.artist}</div>
                </div>
                <div className={`result-provider ${result.provider.toLowerCase()}`}>
                  {result.provider === "YOUTUBE" ? "YouTube" : "Apple Music"}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}