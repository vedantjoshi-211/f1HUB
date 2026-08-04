import React from 'react';

const Pagination = ({ page, totalPages, totalItems, itemName = 'items', setPage }) => {
  if (totalPages <= 1) return null;

  const pages = [];
  const maxVisiblePages = 5;

  let startPage = Math.max(1, page - Math.floor(maxVisiblePages / 2));
  let endPage = startPage + maxVisiblePages - 1;

  if (endPage > totalPages) {
    endPage = totalPages;
    startPage = Math.max(1, endPage - maxVisiblePages + 1);
  }

  for (let i = startPage; i <= endPage; i++) {
    pages.push(i);
  }

  return (
    <div className="flex flex-col sm:flex-row items-center justify-between px-6 py-4 border-t border-border gap-4">
      <p className="text-text-tertiary text-xs">
        Page {page} of {totalPages} · {totalItems} {itemName}
      </p>
      <div className="flex gap-1.5">
        <button
          onClick={() => setPage(p => Math.max(1, p - 1))}
          disabled={page === 1}
          className="btn-secondary text-xs py-1.5 px-2.5 disabled:opacity-40"
        >
          Prev
        </button>
        {startPage > 1 && (
          <>
            <button
              onClick={() => setPage(1)}
              className="btn-secondary text-xs py-1.5 px-2.5"
            >
              1
            </button>
            {startPage > 2 && <span className="text-text-tertiary px-0.5 flex items-end">...</span>}
          </>
        )}
        
        {pages.map(p => (
          <button
            key={p}
            onClick={() => setPage(p)}
            className={`text-xs py-1.5 px-3 rounded-lg font-medium transition-all ${
              page === p
                ? 'bg-f1-teal text-black'
                : 'bg-bg-elevated text-text-secondary hover:bg-border border border-transparent'
            }`}
          >
            {p}
          </button>
        ))}

        {endPage < totalPages && (
          <>
            {endPage < totalPages - 1 && <span className="text-text-tertiary px-0.5 flex items-end">...</span>}
            <button
              onClick={() => setPage(totalPages)}
              className="btn-secondary text-xs py-1.5 px-2.5"
            >
              {totalPages}
            </button>
          </>
        )}
        <button
          onClick={() => setPage(p => Math.min(totalPages, p + 1))}
          disabled={page === totalPages}
          className="btn-secondary text-xs py-1.5 px-2.5 disabled:opacity-40"
        >
          Next
        </button>
      </div>
    </div>
  );
};

export default Pagination;
