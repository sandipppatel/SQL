
CREATE PROCEDURE [Usp_SC_ChatReportActions_Status] 
-- =============================================
-- Author:		Sunil Patel
-- Create date: 9th March 2023
-- Description:	Approve  request 
-- Parameters: Usp_SC_ChatReportActions_Status 9300,7,3547,3456,2 
-- =============================================
-- Add the parameters for the stored procedure here
@CommunityMemberID                 INT          = 0,
@RequestType                       INT          = 0, -- 5-Member 6 - Message Reported
@RequestedByID                     INT          = 0,
@RequestForID                      INT          = 0, -- ActionID of each request
@RequestStatus                     INT          = NULL, -- 1 approve, 0 - reject
@ChatReportActionsID                   INT          = NULL,
@NumberofDay                       INT          = NULL,
@CommunityReportPostID             INT          = NULL,
@ReasonText						   VARCHAR(500) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		IF @RequestType = 5 -- Member Reported
		BEGIN
			 UPDATE ReportMemberTxn
				SET
					MemberActionID = @RequestStatus,
					ChatReportActionsID = @ChatReportActionsID,
					NumberofDay = @NumberofDay,
					CommunityReportPostID=@CommunityReportPostID,
					ReasonText=CASE WHEN ISNULL(@ReasonText,'')<>'' THEN @ReasonText ELSE ReasonText END,
					ActionTakenBy = @CommunityMemberID,
					ActionTakenDate = GETDATE()
				WHERE CreatedBy = @RequestedByID
					AND ReportMemberTxnID = @RequestForID
               
		END
		ELSE
		IF @RequestType = 6 -- Message Reported
		BEGIN

			DECLARE @ReportMemberTxnID AS INT = NULL

			INSERT INTO [dbo].[ReportMemberTxn] ([ReasonText]
					, [CommunityMemberID]
					, [CreatedBy]
					, [CreatedDate]
					, [CommunityReportPostID]
					, [ChatReportActionsID]
					, [NumberOfDay]
					,ActionTakenBy
					,ActionTakenDate					
					,MemberActionID)
				VALUES (
					ISNULL(@ReasonText,''), @CommunityMemberID, @RequestedByID, GETDATE(), @CommunityReportPostID,@ChatReportActionsID
					, @NumberOfDay,@CommunityMemberID,GETDATE(),2

				) 

			SET @ReportMemberTxnID = IDENT_CURRENT('ReportMemberTxn');

			 UPDATE ReportChatTxn
				SET
					ReportMemberTxnID = @ReportMemberTxnID,
					ChatActionID = @RequestStatus,
					ReasonActionID=@CommunityReportPostID,
					ReasonText=CASE WHEN ISNULL(@ReasonText,'')<>'' THEN @ReasonText ELSE ReasonText END,
					ActionTakenBy = @CommunityMemberID,
					ActionTakenDate = GETDATE()
				WHERE CreatedBy = @RequestedByID
					AND ReportChatTxnID = @RequestForID
               
		END
		
		
		SET NOCOUNT OFF;
		SELECT 1
    END TRY
    BEGIN CATCH
        EXEC USP_SC_ErrorHandling
		SELECT 0
    END CATCH;
END

GO

