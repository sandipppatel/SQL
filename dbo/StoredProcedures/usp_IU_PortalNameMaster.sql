CREATE PROCEDURE [usp_IU_PortalNameMaster]
-- =============================================
-- Author		: Nehal T
-- Create date	: 11-14-2016
-- Description	: Insert or update PortalNameMaster for individual 
-- Parameters	: Exec [Usp_IU_PortalNameMaster] 1,N'Monster'
-- =============================================
 @PortalNameID INT=0
,@PortalNameText VARCHAR(50)= ''
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			IF(@PortalNameText <> '' AND @PortalNameText IS NOT NULL)
			BEGIN
				IF (@PortalNameID =0 OR NOT EXISTS (SELECT 1 FROM PortalNameMaster WHERE PortalNameID = @PortalNameID))
				BEGIN
					INSERT INTO [dbo].PortalNameMaster (
						PortalNameText					
						)
					VALUES (
						RTRIM(LTRIM(@PortalNameText))
						)

					SET @ID = IDENT_CURRENT('PortalNameMaster')
				END
				ELSE
				BEGIN
					UPDATE [dbo].PortalNameMaster
					SET PortalNameText = RTRIM(LTRIM(@PortalNameText))					
					WHERE PortalNameID = @PortalNameID

					SET @ID = @PortalNameID
				END
			END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

