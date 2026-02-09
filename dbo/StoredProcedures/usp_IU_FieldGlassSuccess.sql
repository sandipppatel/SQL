


CREATE PROCEDURE [dbo].[usp_IU_FieldGlassSuccess]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 18-01-2016
-- Description	: Get All Record of  FieldGlassMaster
(
@FieldglassID int,
@IsImport bit
)
AS
BEGIN
	BEGIN TRY
		UPDATE FieldGlassMaster
			SET IsImport=@IsImport WHERE FieldglassID=@FieldglassID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

