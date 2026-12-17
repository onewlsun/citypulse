export type EventCategory =
  | 'concert'
  | 'theatre'
  | 'sport'
  | 'exhibition'
  | 'kids';

export type EventMood = 'loud' | 'quiet' | 'date' | 'kids';

export interface CityEvent {
  id: string;
  title: string;
  category: EventCategory;
  moods: EventMood[];
  description: string;
  venue: string;
  district: string;
  address: string;
  startAt: string;
  imageUrl: string;
  priceFrom: number;
  popularity: number;
  coordinates: {
    latitude: number;
    longitude: number;
  };
}
