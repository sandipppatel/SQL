
CREATE PROCEDURE [Usp_SC_Get_InviteCommunityMember]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date: 02-02-2023
-- Description:	Insert community member which are invited
-- Command:     EXEC Usp_SC_Get_InviteCommunityMember 3
-- =============================================
@InviteID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		    select
		    FirstName,  
            LastName, 
            Email,
            CommunityRoleIds,
			CM.CommunityGroupID,
			CC.CommunityClientName
			from InviteCommunityMembers CM with (nolock)
			inner join CommunityGroupMaster GM on CM.CommunityGroupID =Gm.CommunityGroupID
			inner join CommunityClient CC on CC.CommunityClientID =GM.CommunityClientID			 
			Where InviteCommunityMemberId = @InviteID

		    select  IDENT_CURRENT('InviteCommunityMembers');
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

