import { useRef, useState } from 'react';
import { Upload, X, Image, Loader2 } from 'lucide-react';
import { uploadApi } from '../services/api';
import toast from 'react-hot-toast';

/**
 * ImageUploader component
 * Uploads image to Cloudinary via backend, returns URL + publicId
 *
 * @param {string} value - Current image URL (controlled)
 * @param {string} publicId - Current Cloudinary public_id
 * @param {Function} onChange - Called with { url, publicId }
 * @param {string} folder - Cloudinary folder (default: 'boxbox/news')
 */
const ImageUploader = ({ value, publicId, onChange, folder = 'boxbox/news', label = 'Article Image' }) => {
  const [uploading, setUploading] = useState(false);
  const [dragOver, setDragOver] = useState(false);
  const inputRef = useRef(null);

  const handleFile = async (file) => {
    if (!file) return;
    if (!file.type.startsWith('image/')) {
      toast.error('Please select an image file');
      return;
    }
    if (file.size > 10 * 1024 * 1024) {
      toast.error('Image must be under 10 MB');
      return;
    }

    const formData = new FormData();
    formData.append('image', file);
    formData.append('folder', folder);

    setUploading(true);
    try {
      const { data } = await uploadApi.image(formData);
      onChange({ url: data.url, publicId: data.publicId });
      toast.success('Image uploaded!');
    } catch (error) {
      toast.error(error.response?.data?.error || 'Upload failed');
    } finally {
      setUploading(false);
    }
  };

  const handleInputChange = (e) => {
    const file = e.target.files[0];
    if (file) handleFile(file);
  };

  const handleDrop = (e) => {
    e.preventDefault();
    setDragOver(false);
    const file = e.dataTransfer.files[0];
    if (file) handleFile(file);
  };

  const handleRemove = () => {
    onChange({ url: '', publicId: '' });
    if (inputRef.current) inputRef.current.value = '';
  };

  return (
    <div>
      <label className="f1-label">{label}</label>

      {/* Preview */}
      {value ? (
        <div className="relative rounded-xl overflow-hidden border border-border group">
          <img
            src={value}
            alt="Preview"
            className="w-full h-52 object-cover"
          />
          {/* Overlay on hover */}
          <div className="absolute inset-0 bg-black/60 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center gap-3">
            <button
              type="button"
              onClick={() => inputRef.current?.click()}
              className="btn-secondary text-sm py-2"
              disabled={uploading}
            >
              <Upload size={15} />
              Replace
            </button>
            <button
              type="button"
              onClick={handleRemove}
              className="btn-danger text-sm py-2"
            >
              <X size={15} />
              Remove
            </button>
          </div>
          {/* Cloudinary badge */}
          <div className="absolute top-2 right-2">
            <span className="badge badge-teal text-xs">☁ Cloudinary</span>
          </div>
        </div>
      ) : (
        /* Drop zone */
        <div
          onClick={() => !uploading && inputRef.current?.click()}
          onDragOver={(e) => { e.preventDefault(); setDragOver(true); }}
          onDragLeave={() => setDragOver(false)}
          onDrop={handleDrop}
          className={`border-2 border-dashed rounded-xl p-10 flex flex-col items-center gap-3 cursor-pointer
            transition-all duration-200
            ${dragOver
              ? 'border-f1-red bg-f1-red/5'
              : 'border-border hover:border-f1-red/50 hover:bg-bg-elevated/50'
            }
            ${uploading ? 'pointer-events-none opacity-70' : ''}`}
        >
          {uploading ? (
            <>
              <Loader2 size={32} className="text-f1-red animate-spin" />
              <p className="text-text-secondary text-sm font-semibold">Uploading to Cloudinary...</p>
            </>
          ) : (
            <>
              <div className="w-14 h-14 rounded-xl bg-bg-elevated flex items-center justify-center">
                <Image size={24} className="text-text-tertiary" />
              </div>
              <div className="text-center">
                <p className="text-white font-semibold text-sm">
                  Drop image here or <span className="text-f1-red">browse</span>
                </p>
                <p className="text-text-tertiary text-xs mt-1">PNG, JPG, WebP · Max 10 MB</p>
              </div>
            </>
          )}
        </div>
      )}

      <input
        ref={inputRef}
        type="file"
        accept="image/*"
        className="hidden"
        onChange={handleInputChange}
      />
    </div>
  );
};

export default ImageUploader;
