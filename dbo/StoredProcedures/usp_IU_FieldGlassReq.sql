


CREATE PROCEDURE [dbo].[usp_IU_FieldGlassReq]
(
@FieldglassData varchar(max)-- = ''
)
AS
BEGIN
	BEGIN TRY
		INSERT INTO FieldGlassMaster
           ([FieldglassData]
           ,[CreatedDate])	
     VALUES
           (@FieldglassData
           ,GETDATE())           

		select FieldglassID,FieldglassData from FieldGlassMaster where FieldglassID = @@IDENTITY  
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

