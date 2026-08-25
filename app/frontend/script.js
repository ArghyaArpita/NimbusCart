async function loadProducts() {

    const response = await fetch(
        "http://127.0.0.1:8000/api/items"
    );

    const products = await response.json();

    const container = document.getElementById("products");

    container.innerHTML = "";

    products.forEach(product => {

        container.innerHTML += `
            <div class="product-card">

                <h3>${product.name}</h3>

                <p class="price">
                    ₹${product.price}
                </p>

                <p>
                    Stock: ${product.stock}
                </p>

            </div>
        `;
    });
}


async function addProduct() {

    const name =
        document.getElementById("name").value;

    const price =
        document.getElementById("price").value;

    const stock =
        document.getElementById("stock").value;


    await fetch(
        "http://127.0.0.1:8000/api/items",
        {
            method: "POST",

            headers: {
                "Content-Type": "application/json"
            },

            body: JSON.stringify({
                name: name,
                price: Number(price),
                stock: Number(stock)
            })
        }
    );


    // Clear the form

    document.getElementById("name").value = "";
    document.getElementById("price").value = "";
    document.getElementById("stock").value = "";


    // Reload products

    loadProducts();
}


// Load products when the page opens

loadProducts();