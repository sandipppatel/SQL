
CREATE PROCEDURE [Usp_SC_CommunityActions_Status] 
-- =============================================
-- Author:		Sunil Patel
-- Create date: 20th Jan 2023
-- Description:	Approve  request of Role , Event
-- Parameters: Usp_SC_CommunityActions_Status 9300,7,3547,3456,2 
-- =============================================
-- Updated By : Haresh Kyada
-- Updated date: 11th May 2023
-- Desc : Added Actiontakenby

-- =============================================
-- Add the parameters for the stored procedure here
@CommunityMemberID                 INT          = 0,
@RequestType                       INT          = 0, -- 1-Event 2-Role
@RequestedByID                     INT          = 0,
@RequestForID                      INT          = 0, -- ActionID of each request
@RequestStatus                     INT          = NULL, -- 1 approve, 0 - reject
@ReportActionsID                   INT          = NULL,
@NumberofDay                       INT          = NULL,
@CommunityReportPostID             INT          = NULL,
@ReasonText						   VARCHAR(500) = NULL,
@CommunityGroupID				   INT = 0,
@ActionTakenBy INT = 0
AS
BEGIN
	BEGIN TRY
			SET NOCOUNT ON;
		DECLARE @ID INT=1

		IF @RequestType = 1 -- Event Request
			BEGIN
				 UPDATE CommunityEventMaster
					SET
						IsApproved = @RequestStatus,
						--[Description] = @Description,
						ActionTakenBy = @ActionTakenBy,
						ActionTakenDate = GETDATE()
					WHERE CreatedBy = @RequestedByID
						AND CommunityEventID = @RequestForID;
			END 
		ELSE
		IF @RequestType = 2 -- Role Request
			BEGIN
				 UPDATE CommunityGroupMemberRoleTxn
					SET
						IsApproved = @RequestStatus,
						ActionTakenBy = @ActionTakenBy,
						ActionTakenDate = GETDATE(),
						MemberActionID = CASE WHEN @RequestStatus = 1 THEN 2 ELSE 3 END
					WHERE CommunityGroupMemberRoleTxnID = @RequestForID;
			END
		ELSE
		IF @RequestType = 3 -- Mentorship Request
			BEGIN
				 UPDATE CommunityRequest
					SET
						IsApprove = @RequestStatus,
						ActionTakenBy = @ActionTakenBy,
						ActionTakenDate = GETDATE()
					WHERE RequestedBy = @RequestedByID
						AND CommunityRequestID = @RequestForID
						AND CommunityRequestTypeID IN (2,3);
			END
		ELSE
		IF @RequestType = 4 -- Role Assignment
			BEGIN
				 UPDATE CommunityGroupMemberRoleTxn
					SET
						MemberActionID = @RequestStatus,
						ActionTakenBy=@ActionTakenBy						
					WHERE CommunityMemberID = @ActionTakenBy
						AND CommunityGroupMemberRoleTxnID = @RequestForID;
			END
		ELSE
		IF @RequestType = 5 -- Member Reported
			BEGIN
				 UPDATE ReportMemberTxn
					SET
						MemberActionID = @RequestStatus,
						ReportActionsID = @ReportActionsID,
						NumberofDay = @NumberofDay,
						CommunityReportPostID=@CommunityReportPostID,
						ReasonText=CASE WHEN ISNULL(@ReasonText,'')<>'' THEN @ReasonText ELSE ReasonText END,
						ActionTakenBy = @ActionTakenBy,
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
						, [ReportActionsID]
						, [NumberOfDay]
						,ActionTakenBy
						,ActionTakenDate
						,CommunityGroupID
						,MemberActionID)
					VALUES (
						ISNULL(@ReasonText,''), @CommunityMemberID, @RequestedByID, GETDATE(), @CommunityReportPostID,@ReportActionsID
						, @NumberOfDay,@ActionTakenBy,GETDATE(),@CommunityGroupID,2

					) 

				SET @ReportMemberTxnID = IDENT_CURRENT('ReportMemberTxn');
				SET @ID=@ReportMemberTxnID
				 UPDATE ReportPostTxn
					SET
						ReportMemberTxnID = @ReportMemberTxnID,
						PostActionID = @RequestStatus,
						CommunityReportPostID=@CommunityReportPostID,
						ReasonText=CASE WHEN ISNULL(@ReasonText,'')<>'' THEN @ReasonText ELSE ReasonText END,
						ActionTakenBy = @ActionTakenBy,
						ActionTakenDate = GETDATE()
					WHERE CreatedBy = @RequestedByID
						AND ReportPostTxnID = @RequestForID
               
			END
		ELSE
		IF @RequestType = 7 -- Event Invitation
			BEGIN
				UPDATE CommunityEventParticipant
					SET	
						EventStatusID = @RequestStatus
					WHERE CommunityMemberID = @CommunityMemberID
						AND CommunityEventParticipantID = @RequestForID
               
			END		
		SET NOCOUNT OFF;
		SELECT @ID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
		SELECT 0
    END CATCH;
END

GO

