

CREATE PROCEDURE [Beta_usp_IU_AnotherUserFileTXN]
	-- =============================================
	-- Author: Riyaz
	-- Create date	: 5-17-2016
	-- Description	: Insert or update FeedbackFile for individual 
	/*Parameters	: Exec [Usp_IU_AnotherUserFileTXN] 
*/
	-- =============================================
	@FeedbackByAnotherUserID int=0
	,@FeedbackFileTxnID int=0
	,@CompanyID tinyint=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		BEGIN
				Insert into AnotherUserFileTXN
				(
				    FeedbackByAnotherUserID,
				    FeedbackFileTxnID
					,CompanyID
				)
				values(
				    @FeedbackByAnotherUserID,
				    @FeedbackFileTxnID
					,@CompanyID
				)
				SET @ID = IDENT_CURRENT('AnotherUserFileTXN')
				select @ID
			END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

