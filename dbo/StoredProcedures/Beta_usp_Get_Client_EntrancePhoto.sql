CREATE PROCEDURE [Beta_usp_Get_Client_EntrancePhoto]
-- =============================================
-- Author		: Sweta Rana 
-- Create date	: 20-12-2019
-- Description	: Get Client Entrance Photo
--Parameters	: Exec [Beta_usp_Get_Client_EntrancePhoto] 
	-- =============================================
 @ClientID INT =0
 ,@CompanyID TINYINT =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	SELECT  CM.EntranceFileName as EntrancePhotoName
		,CM.EntranceFile as EntrancePhotoFile
		,CM.EntranceFileType as EntrancePhotoType
		FROM ClientMaster CM WITH(NOLOCK)												
		WHERE CM.ClientID=@ClientID
		AND CompanyID=@CompanyID					
	
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

