script.Parent.MouseButton1Click:Connect(function()
    _G.CamPos -= Vector3.new(0, _G.CamSpeed, 0)
    _G.UpdateCamera()
end)
