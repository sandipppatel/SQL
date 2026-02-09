
CREATE PROCEDURE [Usp_SC_Get_Comm_Member_ByEmail]
-- =============================================
-- Author		:   Aravindhan
-- Create date	:	27-12-2022
-- Description	:   get GetUserLogin to Login in to the system
-- Parameters	:	Exec Usp_SC_Get_Comm_Member_ByEmail 't2@rangam.com'
-- =============================================

 --new Claim(ClaimTypes.NameIdentifier, Convert.ToString(response.Item2.UserID)),
 --                               new Claim(ClaimTypes.Name, response.Item2.DisplayUserName),
 --                               new Claim(ClaimTypes.Email, response.Item2.UserEmail),
 --                               new Claim(ClaimTypes.Role, response.Item2.RoleName),


-- Add the parameters for the stored procedure here	
@UserEmail VARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY  
		  SELECT TOP 1 
						CMM.Email AS UserEmail,
						CMP.FirstName AS DisplayUserName,
						CMM.CommunityMemberID AS UserID
					FROM CommunityMemberMaster CMM WITH (NOLOCK) 						
						LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK) on CMP.CommunityMemberID = CMM.CommunityMemberID 
						LEFT JOIN CommunityMemberRoleTxn CMRT WITH (NOLOCK) on CMRT.CommunityMemberID = CMM.CommunityMemberID 
						LEFT JOIN CommunityRoleMaster CRM WITH (NOLOCK) on CMRT.CommunityRoleID = CRM.CommunityRoleID 

					WHERE Email = @userEmail  
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

