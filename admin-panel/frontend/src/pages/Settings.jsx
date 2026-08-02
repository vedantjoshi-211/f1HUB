import { useState } from 'react';
import { useAuth } from '../context/AuthContext';
import {
  Settings as SettingsIcon, Key, Cloud, Bell, Database, CheckCircle,
  ExternalLink, Copy, AlertCircle, ChevronDown, ChevronRight
} from 'lucide-react';
import toast from 'react-hot-toast';

const Section = ({ title, icon: Icon, color = 'text-f1-red', children, defaultOpen = false }) => {
  const [open, setOpen] = useState(defaultOpen);
  return (
    <div className="f1-card border border-border-highlight">
      <button
        onClick={() => setOpen(!open)}
        className="flex items-center gap-3 w-full text-left"
      >
        <div className={`w-9 h-9 rounded-lg bg-bg-elevated flex items-center justify-center flex-shrink-0`}>
          <Icon size={17} className={color} />
        </div>
        <h3 className="text-white font-bold flex-1">{title}</h3>
        {open ? <ChevronDown size={16} className="text-text-tertiary" /> : <ChevronRight size={16} className="text-text-tertiary" />}
      </button>
      {open && <div className="mt-5 space-y-4">{children}</div>}
    </div>
  );
};

const EnvRow = ({ label, value, secret = false }) => {
  const [show, setShow] = useState(false);
  const displayValue = secret && !show ? '••••••••••••••••' : (value || 'Not configured');

  const copy = () => {
    if (value) {
      navigator.clipboard.writeText(value);
      toast.success('Copied!');
    }
  };

  return (
    <div className="flex items-center justify-between p-3 rounded-lg bg-bg-primary border border-border">
      <div>
        <p className="text-text-tertiary text-xs font-bold uppercase tracking-wider">{label}</p>
        <code className="text-text-primary text-sm mt-0.5 block">{displayValue}</code>
      </div>
      <div className="flex gap-2">
        {secret && value && (
          <button
            onClick={() => setShow(!show)}
            className="p-1.5 rounded-lg hover:bg-bg-elevated text-text-tertiary hover:text-white transition-colors text-xs font-semibold"
          >
            {show ? 'Hide' : 'Show'}
          </button>
        )}
        {value && (
          <button onClick={copy} className="p-1.5 rounded-lg hover:bg-bg-elevated text-text-tertiary hover:text-white transition-colors">
            <Copy size={13} />
          </button>
        )}
        {value ? (
          <CheckCircle size={16} className="text-f1-teal ml-1 self-center" />
        ) : (
          <AlertCircle size={16} className="text-f1-red ml-1 self-center" />
        )}
      </div>
    </div>
  );
};

const Settings = () => {
  const { user } = useAuth();

  const envVars = {
    MONGODB_URI: import.meta.env.VITE_MONGODB_URI || null,
    FIREBASE_API_KEY: import.meta.env.VITE_FIREBASE_API_KEY,
    FIREBASE_PROJECT_ID: import.meta.env.VITE_FIREBASE_PROJECT_ID,
    FIREBASE_AUTH_DOMAIN: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN,
    FIREBASE_MESSAGING_SENDER_ID: import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID,
    CLOUDINARY_CLOUD_NAME: import.meta.env.VITE_CLOUDINARY_CLOUD_NAME || null,
  };

  return (
    <div className="max-w-3xl mx-auto space-y-6">
      <div className="page-header">
        <div>
          <h1 className="page-title">Settings</h1>
          <p className="page-subtitle">Configuration and setup guide</p>
        </div>
      </div>

      {/* Admin Info */}
      <div className="f1-card border border-f1-red/20 bg-f1-red/5">
        <div className="flex items-center gap-4">
          <div className="w-12 h-12 rounded-full bg-f1-red/20 border border-f1-red/40 flex items-center justify-center flex-shrink-0">
            <span className="text-f1-red font-black text-xl">
              {user?.email?.[0]?.toUpperCase()}
            </span>
          </div>
          <div>
            <p className="text-white font-bold">Logged in as Admin</p>
            <p className="text-text-secondary text-sm">{user?.email}</p>
            <p className="text-text-tertiary text-xs mt-0.5">UID: {user?.uid}</p>
          </div>
        </div>
      </div>

      {/* MongoDB */}
      <Section title="MongoDB Atlas" icon={Database} color="text-green-400" defaultOpen>
        <p className="text-text-secondary text-sm">
          Your MongoDB Atlas cluster is connected via the <code className="text-f1-teal bg-f1-teal/10 px-1 rounded text-xs">MONGODB_URI</code> in the backend <code className="text-f1-teal bg-f1-teal/10 px-1 rounded text-xs">.env</code> file.
        </p>
        <div className="p-3 rounded-lg bg-bg-primary border border-green-900/30">
          <p className="text-text-tertiary text-xs font-bold uppercase tracking-wider mb-1">Cluster</p>
          <code className="text-green-400 text-sm">f1hub.dq7dtcv.mongodb.net</code>
        </div>
        <a
          href="https://cloud.mongodb.com"
          target="_blank"
          rel="noopener noreferrer"
          className="btn-secondary text-sm w-fit"
        >
          <ExternalLink size={14} />
          Open MongoDB Atlas
        </a>
      </Section>

      {/* Firebase */}
      <Section title="Firebase Configuration" icon={Bell} color="text-f1-gold" defaultOpen>
        <p className="text-text-secondary text-sm">
          Firebase Auth and FCM keys. Add these to <code className="text-f1-teal bg-f1-teal/10 px-1 rounded text-xs">frontend/.env</code>
        </p>
        <div className="space-y-2">
          <EnvRow label="Firebase API Key" value={envVars.FIREBASE_API_KEY} secret />
          <EnvRow label="Project ID" value={envVars.FIREBASE_PROJECT_ID} />
          <EnvRow label="Auth Domain" value={envVars.FIREBASE_AUTH_DOMAIN} />
          <EnvRow label="Messaging Sender ID" value={envVars.FIREBASE_MESSAGING_SENDER_ID} />
        </div>
        <a
          href="https://console.firebase.google.com"
          target="_blank"
          rel="noopener noreferrer"
          className="btn-secondary text-sm w-fit"
        >
          <ExternalLink size={14} />
          Open Firebase Console
        </a>
      </Section>

      {/* Cloudinary */}
      <Section title="Cloudinary Storage" icon={Cloud} color="text-blue-400">
        <p className="text-text-secondary text-sm">
          Image uploads go to Cloudinary. Add keys to <code className="text-f1-teal bg-f1-teal/10 px-1 rounded text-xs">backend/.env</code>
        </p>
        <div className="bg-bg-primary rounded-lg p-4 border border-border">
          <p className="text-text-tertiary text-xs font-bold uppercase tracking-wider mb-2">Required .env keys</p>
          <pre className="text-sm font-mono text-text-secondary space-y-1">
            {`CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret`}
          </pre>
        </div>
        <div className="flex items-start gap-2 p-3 rounded-lg bg-bg-elevated border border-border">
          <AlertCircle size={14} className="text-f1-gold flex-shrink-0 mt-0.5" />
          <p className="text-text-secondary text-xs">
            Setup: <a href="https://cloudinary.com" target="_blank" rel="noopener noreferrer" className="text-f1-teal hover:underline">cloudinary.com</a> → Sign up free →
            Dashboard → copy Cloud Name, API Key, Secret
          </p>
        </div>
        <a
          href="https://cloudinary.com/console"
          target="_blank"
          rel="noopener noreferrer"
          className="btn-secondary text-sm w-fit"
        >
          <ExternalLink size={14} />
          Open Cloudinary Console
        </a>
      </Section>

      {/* Firebase Admin SDK */}
      <Section title="Firebase Admin SDK" icon={Key} color="text-f1-red">
        <p className="text-text-secondary text-sm">
          Required for sending FCM notifications from the backend.
        </p>
        <ol className="space-y-2 text-sm text-text-secondary">
          {[
            'Go to Firebase Console → Project Settings → Service Accounts',
            'Click "Generate new private key"',
            'Download the JSON file',
            'Save it as backend/serviceAccountKey.json',
            'Add your admin UID to backend/.env as ADMIN_UID',
          ].map((step, i) => (
            <li key={i} className="flex items-start gap-2.5">
              <span className="w-5 h-5 rounded-full bg-f1-red/20 border border-f1-red/30 text-f1-red text-xs
                               font-bold flex items-center justify-center flex-shrink-0 mt-0.5">{i + 1}</span>
              {step}
            </li>
          ))}
        </ol>
        <a
          href="https://console.firebase.google.com"
          target="_blank"
          rel="noopener noreferrer"
          className="btn-primary text-sm w-fit"
        >
          <ExternalLink size={14} />
          Firebase Console → Service Accounts
        </a>
      </Section>
    </div>
  );
};

export default Settings;
