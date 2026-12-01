import { useParams } from 'react-router'

function ProductDetail() {
  const { slug } = useParams()

  return <h1 className="text-2xl font-semibold text-silver">Product: {slug}</h1>
}

export default ProductDetail