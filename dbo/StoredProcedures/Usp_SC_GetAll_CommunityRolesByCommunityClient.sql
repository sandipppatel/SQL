
CREATE PROCEDURE [Usp_SC_GetAll_CommunityRolesByCommunityClient]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	2 feb 2022
-- Description:	GetAll CommunityRoles for Community Member for RoleRequest Module:: Employer portal
-- EXEC Usp_SC_GetAll_CommunityRolesByCommunityClient 3582
-- =============================================
-- Add the parameters for the stored procedure here
@ClientID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

	           SELECT CMM.CommunityMemberID,
                      CMM.Email,
                      CMP.FirstName,
					  CMP.LastName,
					  COALESCE((select top 1 IsVerify from CandidateAppVerification WITH (NOLOCK) WHERE VerificationEmail = CMM.Email),0) AS IsVerify,
                      CMRT.CommunityRoleID,
                      CRM.CommunityRoleText,
                      CMRT.[Description] AS MentorOrMenteeDescription,
                      CAST(CMRT.CreatedDate AS DATE) AS CreatedDate,
                      CMRT.IsApproved,
                      CMRT.CommunityMemberRoleTxnID,
					  CC.UserID   UserID,
					  jt.JobTitleText,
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
                               left join UserCommunityMappingTxn CC WITH (NOLOCK) ON CC.CommunityMemberID =CMM.CommunityMemberID
							   inner join CommunityClient com with(nolock) on com.CommunityClientID=ccmt.CommunityClientID                             
							   left join UserMaster UM	WITH (NOLOCK) ON CC.UserId = Um.UserId	
							   left join JobTitleMaster jt  WITH (NOLOCK) ON  jt.jobtitleid  = UM.jobtitleid					  
						       WHERE com.clientID=@ClientID AND CRM.CommunityRoleID != 6
                                          -- AND CMRT.CommunityRoleID NOT IN(1)
                                          --AND CMRT.CommunityRoleID < 7
                                          AND CRM.IsActive = 1
                                         -- AND CMRT.IsApproved IS NULL
                                     --ORDER BY CMRT.CreatedDate DESC;
			   union 

			   SELECT CMM.CommunityMemberID,
                      CMM.Email,
                      CMP.FirstName,
					  CMP.LastName,
					  COALESCE((select top 1 IsVerify from CandidateAppVerification WITH (NOLOCK) WHERE VerificationEmail = CMM.Email),0) AS IsVerify,
                      CMRT.CommunityRoleID,
                      CRM.CommunityRoleText,
                      CMRT.[Description] AS MentorOrMenteeDescription,
                      CAST(CMRT.CreatedDate AS DATE) AS CreatedDate,
                      CMRT.IsApproved,
                      CMRT.CommunityMemberRoleTxnID,
					  CC.UserID   UserID,
					  jt.JobTitleText,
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
                               left join UserCommunityMappingTxn CC WITH (NOLOCK) ON CC.CommunityMemberID =CMM.CommunityMemberID
							   inner join CommunityClient com with(nolock) on com.CommunityClientID=ccmt.CommunityClientID                             
							   left join UserMaster UM	WITH (NOLOCK) ON CC.UserId = Um.UserId	
							   left join JobTitleMaster jt  WITH (NOLOCK) ON  jt.jobtitleid  = UM.jobtitleid					  
						       WHERE com.clientID=@ClientID AND CRM.CommunityRoleID = 6
							   and CCMT.CommunityMemberID not in  
							   ( SELECT CMM.CommunityMemberID
                                                 FROM CommunityMemberRoleTxn CMRT WITH (NOLOCK)
                               INNER JOIN CommunityClientMemberTxn CCMT WITH (NOLOCK) ON CCMT.CommunityMemberID = CMRT.CommunityMemberID
                               INNER JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON CMM.CommunityMemberID = CMRT.CommunityMemberID
							   inner join CommunityClient com with(nolock) on com.CommunityClientID=ccmt.CommunityClientID                             				  
						       WHERE com.clientID=@ClientID AND CMRT.CommunityRoleID != 6)
                                          -- AND CMRT.CommunityRoleID NOT IN(1)
                                          --AND CMRT.CommunityRoleID < 7
                                          --AND CRM.IsActive = 1)
                                         -- AND CMRT.IsApproved IS NULL
                                     --ORDER BY CMRT.CreatedDate DESC)
                                          -- AND CMRT.CommunityRoleID NOT IN(1)
                                          --AND CMRT.CommunityRoleID < 7
                                          AND CRM.IsActive = 1
                                         -- AND CMRT.IsApproved IS NULL
                                    -- ORDER BY CMRT.CreatedDate DESC

             
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

