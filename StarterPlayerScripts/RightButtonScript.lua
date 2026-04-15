script.Parent.MouseButton1Click:Connect(function()
    _G.CamPos += Vector3.new(_G.CamSpeed, 0, 0)
    _G.UpdateCamera()
end)
