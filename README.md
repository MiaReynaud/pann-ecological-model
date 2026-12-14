# pann-ecological-model
The ecological module of the pann model

## How to install it

### Agent-Based Simulation

1. [Install Cormas](https://cormas.org/download). The model needs the development version of Cormas (`1.0-dev`), in Pharo 13.
2. In Cormas, open **Cormas > Models**, then choose **Load > From Git…**.
3. Paste this into **URL**, then press **Install**:

   ```
   https://github.com/olekscode/pann-ecological-model
   ```

Or execute this in a Playground (select it and press Ctrl+D, or Cmd+D on Mac):

```st
CMWorkspace currentOrChoose
	installModelFrom: 'https://github.com/MiaReynaud/pann-ecological-model'
```
