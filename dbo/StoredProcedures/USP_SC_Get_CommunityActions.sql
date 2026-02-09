
CREATE PROCEDURE [USP_SC_Get_CommunityActions]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 20th Jan 2022
-- Description:	Get community action details
-- Parameters : Exec [dbo].[USP_SC_Get_CommunityActions] 77
-- =============================================
-- Add the parameters for the stored procedure here
	 @ActionID	 INT = 0,
	 @ActionTypeID INT= 0
AS
BEGIN
	IF @ActionTypeID=1 --'EventRequest'
		EXEC USP_SC_Get_EventRequest @ActionID

	ELSE IF @ActionTypeID=2 --'RoleRequest'
		EXEC USP_SC_Get_RoleRequest @ActionID

	ELSE IF @ActionTypeID=3 --'MentorshipRequest'
		EXEC USP_SC_Get_MentorshipRequest @ActionID

	ELSE IF @ActionTypeID=5 --'MemberReported'
		EXEC USP_SC_Get_MemberReported @ActionID

	ELSE IF @ActionTypeID=6 --'MessageReported'
		EXEC USP_SC_Get_MessageReported @ActionID
END

GO

