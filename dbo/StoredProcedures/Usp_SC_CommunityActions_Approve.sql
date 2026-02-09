
CREATE PROCEDURE [Usp_SC_CommunityActions_Approve] 
-- =============================================
-- Author:		Sunil Patel
-- Create date: 20th Jan 2023
-- Description:	Approve  request of Role , Event
-- Parameters: Usp_SC_CommunityActions_Approve 3505,1,3547,3,1 
-- =============================================
-- Add the parameters for the stored procedure here
@CommunityMemberID                 INT          = 0,
@RequestType                       INT          = 0, -- 1-Event 2-Role
@RequestedByID                     INT          = 0,
@RequestForID                      INT          = 0, -- ActionID of each request
@RequestStatus                     BIT          = NULL -- 1 approve, 0 - reject
--@Description                       VARCHAR(500) = NULL
AS
BEGIN
	IF @RequestType = 1 -- Event Request
	BEGIN
		 UPDATE CommunityEventMaster
            SET
                IsApproved = @RequestStatus,
                --[Description] = @Description,
                ModifiedBy = @CommunityMemberID,
                ModifiedDate = GETDATE()
            WHERE CreatedBy = @RequestedByID
                AND CommunityEventID = @RequestForID;
	END 
	ELSE
    IF @RequestType = 2 -- Role Request
	BEGIN
		 UPDATE CommunityMemberRoleTxn
            SET
                IsApproved = @RequestStatus
                --RejectReason = @Description
            WHERE CommunityMemberID = @RequestedByID
                AND CommunityMemberRoleTxnID = @RequestForID;
	END
	ELSE
    IF @RequestType = 3 -- Mentorship Request
	BEGIN
		 UPDATE CommunityRequest
            SET
                IsApprove = @RequestStatus
            WHERE RequestedBy = @RequestedByID
                AND CommunityRequestID = @RequestForID
                AND CommunityRequestTypeID = 2;
	END
	--ELSE
 --   IF @RequestType = 5 -- Member Reported
	--BEGIN
		
	--END
	--ELSE
 --   IF @RequestType = 6 -- Message Reported
	--BEGIN
		
	--END

END

GO

