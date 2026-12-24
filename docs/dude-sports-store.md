# DUDE SPORTS store

The `S` template is reserved for DUDE SPORTS. Its logo and five distinct product photographs are stored in `wwwroot/store-branding/dude-sports/`. The white hoodie photograph supplied twice is represented by one product.

The catalog has four hoodies and one jacket in two categories. Prices, sizes, and stock were not supplied, so the products use price on request and the storefront links inquiries to Instagram. The store is configured as a catalog until selling details are supplied.

The store was provisioned against the connected database on 2026-12-24 using `--seed-dude-sports`. The process applied the `S` theme migration, created the confirmed owner, and populated five products. The supplied password is not stored in source control. This path activated the owner directly; it did not send a verification email.

The existing hosted API was used to upload the logo and product photos. The store, category, and product image URLs now point to hosted files. Re-running the seed preserves these hosted URLs and removes the initial local image records. The sibling frontend deployment contains the `S` design and its generated store preview.
