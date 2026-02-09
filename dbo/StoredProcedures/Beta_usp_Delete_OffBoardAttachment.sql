CREATE PROCEDURE [Beta_usp_Delete_OffBoardAttachment] 
--Author		: Sweta Rana
--Created On	: 24/7/2019
--Description	: Delete Offboad attachment 
--Parameters	: EXEC  [dbo].[Beta_usp_Delete_OffBoardAttachment] 
 @CompanyID TINYINT=1
,@OffBoardChecklistAttachmentID INT=0
,@OffBoardingChecklistTxnID INT=0

AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		
		
		BEGIN
		IF EXISTS(SELECT 1 FROM OffBoardingChecklistAttachment WITH(NOLOCK) WHERE OffBoardChecklistAttachmentID=@OffBoardChecklistAttachmentID 
				  AND OffBoardingChecklistTxnID=@OffBoardingChecklistTxnID)
		BEGIN
		
				DELETE FROM OffBoardingChecklistAttachment 
				WHERE OffBoardChecklistAttachmentID=@OffBoardChecklistAttachmentID
				  AND OffBoardingChecklistTxnID=OffBoardingChecklistTxnID
				  AND CompanyID=@CompanyID
		END
			SELECT @OffBoardChecklistAttachmentID
		END
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

