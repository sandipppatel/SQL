
CREATE PROCEDURE [Usp_SC_GetAll_CommunityRolesByCommunityClient_test]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	2 feb 2022
-- Description:	GetAll CommunityRoles for Community Member for RoleRequest Module:: Employer portal
-- EXEC Usp_SP_GetAll_CommunityRolesByCommunityClient 3417
-- =============================================
-- Add the parameters for the stored procedure here
@ClientID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             DECLARE @CommunityClientID INT= 3409;
             SET @CommunityClientID =
             (
                 SELECT top 1 CommunityClientID 
				 FROM CommunityClient  
				 WHERE ClientID = @ClientID
             );  
	

	           SELECT CMM.CommunityMemberID,
                      CMM.Email,
                      CMP.FirstName,
					  CMP.LastName,
                      CMRT.CommunityRoleID,
                      CRM.CommunityRoleText,
                      CMRT.[Description] AS MentorOrMenteeDescription,
                      CAST(CMRT.CreatedDate AS DATE) AS CreatedDate,
                      CMRT.IsApproved,
                      CMRT.CommunityMemberRoleTxnID,
					  (SELECT IsActive FROM CommunityMemberActivation CMA WITH (NOLOCK) WHERE CMA.CommunityMemberID = CMM.CommunityMemberID) AS IsActive,
                      CASE
                         WHEN CMRT.CommunityMemberRoleTxnID IS NULL
                         THEN 0
                         ELSE 1
                      END AS IsChecked                                 
                      FROM CommunityMemberRoleTxn CMRT WITH (NOLOCK)
                               INNER JOIN CommunityClientMemberTxn CCMT WITH (NOLOCK) ON CCMT.CommunityMemberID = CMRT.CommunityMemberID
                               INNER JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON CMM.CommunityMemberID = CMRT.CommunityMemberID
						       INNER JOIN CommunityMemberProfile CMP WITH (NOLOCK) ON CMP.CommunityMemberID = CMRT.CommunityMemberID
                               INNER JOIN CommunityRoleMaster CRM WITH (NOLOCK) ON CRM.CommunityRoleID = CMRT.CommunityRoleID
                          WHERE CCMT.CommunityClientID = @CommunityClientID
                                          -- AND CMRT.CommunityRoleID NOT IN(1)
                                          --AND CMRT.CommunityRoleID < 7
                                          AND CRM.IsActive = 1
                                         -- AND CMRT.IsApproved IS NULL
                                     ORDER BY CMRT.CreatedDate DESC;
             
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

