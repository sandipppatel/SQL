CREATE PROCEDURE [Beta_usp_OffBoardApproveChecklist] 
--Author		: Sweta Rana
--Created On	: 26/7/2019
--Description	: Update IsChecklist Approved  
--Parameters	: EXEC  [dbo].[Beta_usp_Delete_OffBoardAttachment] 
 @CompanyID TINYINT=1
,@OffBoardingChecklistTxnID INT=0

AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		
		
		BEGIN
		IF EXISTS(SELECT 1 FROM OffBoardingChecklistTxn WITH(NOLOCK) WHERE OffBoardingChecklistTxnID=@OffBoardingChecklistTxnID 
				  AND CompanyID=@CompanyID)
		BEGIN
		
			UPDATE OffBoardingChecklistTxn SET IsChecklistApproved=1 WHERE OffBoardingChecklistTxnID=@OffBoardingChecklistTxnID 
				  AND CompanyID=@CompanyID
		END
			SELECT @OffBoardingChecklistTxnID
		END
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

