
CREATE PROCEDURE [Usp_SC_Comm_GetAll_CommunityRoleMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 17-08-2018
-- Description	: Get All Record of dbo.CommunityRoleMaster
--Parameters	: Exec [Usp_SC_Comm_GetAll_CommunityRoleMaster] 1 
-- =============================================
@CommunityMemberID  INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			     
             SELECT CRM.CommunityRoleID,
                    CommunityRoleText	
             FROM CommunityRoleMaster CRM WITH (NOLOCK)
                  LEFT JOIN CommunityMemberRoleTxn CMR WITH (NOLOCK) ON CRM.CommunityRoleID = CMR.CommunityRoleID
                 where CMR.CommunityMemberID = @CommunityMemberID         
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

