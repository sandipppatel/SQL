
CREATE PROCEDURE[Usp_SC_I_InviteCommunityMembers]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date: 02-02-2023
-- Description:	Insert community member which are invited
-- Command:     EXEC Usp_SC_I_InviteCommunityMembers 3620, 9300
-- =============================================
@CommunityGroupId AS INT = 0,
@FirstName nvarchar(50),
@LastName nvarchar(50), 
@EMail nvarchar(100),
@CommunityRoleIds varchar(50) NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 Insert into InviteCommunityMembers
		 (  
		    FirstName,  
            LastName, 
            EMail,
            CommunityRoleIds,
			CommunityGroupID )
		 Values
		 (
	        @FirstName,
            @LastName, 
            @EMail,
            @CommunityRoleIds,
	        @CommunityGroupId
		 )
		 select  IDENT_CURRENT('InviteCommunityMembers');
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

