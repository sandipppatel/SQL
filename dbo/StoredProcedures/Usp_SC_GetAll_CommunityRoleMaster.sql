
CREATE PROCEDURE [Usp_SC_GetAll_CommunityRoleMaster]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	:16-02-2022
-- Description	: Get All Record of dbo.CommunityRoleMaster
--Parameters	: Exec [Usp_Comm_SP_GetAll_CommunityRoleMaster] 
-- =============================================
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
          select CommunityRoleID,CommunityRoleText from CommunityRoleMaster WITH(NOLOCK)
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;        
         END CATCH;
     END;

GO

