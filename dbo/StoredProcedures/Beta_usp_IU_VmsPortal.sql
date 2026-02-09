
CREATE PROCEDURE [Beta_usp_IU_VmsPortal]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 21-Aug-2020
-- Description	: Insert or update ClientPortalMaster for individual 
-- Parameters	: Exec [Beta_usp_IU_MSPMaster] 1,N'Acro XRM'
-- =============================================
 @ClientPortalID INT=0
,@ClientPortalName VARCHAR(100)= NULL
,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@ClientPortalName <>'' and @ClientPortalName is not null)
		BEGIN
			IF (@ClientPortalID = 0 or NOT EXISTS (SELECT 1 FROM ClientPortalMaster WHERE ClientPortalID = @ClientPortalID))
			BEGIN
				INSERT INTO [dbo].ClientPortalMaster(
					ClientPortalName
					,Description
					,CompanyID					
					)
				VALUES (
					RTRIM(LTRIM(@ClientPortalName))
					,RTRIM(LTRIM(@ClientPortalName))
					,@CompanyID					
					)

				SET @ID = IDENT_CURRENT('MSPMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientPortalMaster
				SET ClientPortalName = RTRIM(LTRIM(@ClientPortalName))
				,Description = RTRIM(LTRIM(@ClientPortalName))
				,CompanyID = @CompanyID					
				WHERE ClientPortalID = @ClientPortalID

				SET @ID = @ClientPortalID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

