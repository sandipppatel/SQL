CREATE PROCEDURE [Beta_usp_Get_Interview_EntrancePhoto]
-- =============================================
-- Author		: Sweta Rana 
-- Create date	: 22-10-2019
-- Description	: Get Interview Entrance Photo
--Parameters	: Exec [Beta_usp_Get_Interview_EntrancePhoto] 
	-- =============================================
 @InterviewDetailID INT =0
 ,@CompanyID TINYINT =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	SELECT  I.EnteranceFileName as EnterancePhotoName
		,I.EnteranceFile as EnterancePhotoFile
		,I.EnteranceFileType as EnterancePhotoType
		FROM InterviewDetail I WITH(NOLOCK)												
		WHERE I.InterviewDetailID = @InterviewDetailID
	--AND I.CompanyID=@CompanyID					
	
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

