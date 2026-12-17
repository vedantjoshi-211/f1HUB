/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        // BOX BOX Color Palette — mirrors app_theme.dart
        bg: {
          primary: '#070707',
          secondary: '#0A0A0A',
          card: '#0F0F0F',
          elevated: '#141414',
        },
        f1: {
          red: '#F51D31',
          'red-dark': '#C01525',
          'red-light': '#FF3347',
          gold: '#FFC906',
          silver: '#C0C0C0',
          bronze: '#CD7F32',
          teal: '#00D2BE',
        },
        text: {
          primary: '#FFFFFF',
          secondary: '#8F8F8F',
          tertiary: '#606060',
        },
        border: {
          DEFAULT: '#1F1F1F',
          highlight: '#2A2A2A',
        },
        team: {
          redbull: '#3671C6',
          ferrari: '#E8002D',
          mercedes: '#27F4D2',
          mclaren: '#FF8000',
        },
      },
      fontFamily: {
        f1: ['"Titillium Web"', 'sans-serif'],
        sans: ['"Titillium Web"', 'sans-serif'],
      },
      backgroundImage: {
        'hero-gradient': 'linear-gradient(135deg, #1A0000, #070707)',
        'card-gradient': 'linear-gradient(135deg, #141414, #0F0F0F)',
        'red-gradient': 'linear-gradient(90deg, #E8002D, #B5001F)',
        'gold-gradient': 'linear-gradient(135deg, #FFC906, #FF9800)',
        'sidebar-gradient': 'linear-gradient(180deg, #0A0A0A 0%, #070707 100%)',
      },
      boxShadow: {
        'red-glow': '0 0 20px rgba(245, 29, 49, 0.4), 0 0 40px rgba(245, 29, 49, 0.2)',
        'red-glow-lg': '0 0 40px rgba(245, 29, 49, 0.3)',
        'card': '0 4px 12px rgba(0, 0, 0, 0.5)',
        'teal-glow': '0 0 20px rgba(0, 210, 190, 0.3)',
      },
      animation: {
        'pulse-red': 'pulseRed 2s ease-in-out infinite',
        'slide-in': 'slideIn 0.3s ease-out',
        'fade-in': 'fadeIn 0.2s ease-out',
        'spin-slow': 'spin 3s linear infinite',
      },
      keyframes: {
        pulseRed: {
          '0%, 100%': { opacity: '1' },
          '50%': { opacity: '0.5' },
        },
        slideIn: {
          from: { transform: 'translateX(-100%)', opacity: '0' },
          to: { transform: 'translateX(0)', opacity: '1' },
        },
        fadeIn: {
          from: { opacity: '0', transform: 'translateY(4px)' },
          to: { opacity: '1', transform: 'translateY(0)' },
        },
      },
    },
  },
  plugins: [],
};
