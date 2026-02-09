
CREATE PROCEDURE [Usp_SC_GetAll_CommunityRolesforGroup]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	:16-02-2022
-- Description	: Get All Record of dbo.CommunityRoleMaster
--Parameters	: Exec [Usp_SC_GetAll_CommunityRolesforGroup] 
-- =============================================
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
              Select 
			     CommunityRoleID,
				 CommunityRoleText,
				 Description 
			  From CommunityRoleMaster
			  Where (CommunityRoleID < 6 and CommunityRoleID != 3) 
			  or CommunityRoleID = 14			 
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;        
         END CATCH;
     END;

GO

