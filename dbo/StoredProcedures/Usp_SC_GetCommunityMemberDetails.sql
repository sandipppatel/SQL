
CREATE PROCEDURE[Usp_SC_GetCommunityMemberDetails]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	10 March 2022
-- Description:	GetAll CommunityRoles for Community Member for RoleRequest Module:: Employer portal
-- EXEC Usp_SC_GetCommunityMemberDetails 5729
-- =============================================
-- Add the parameters for the stored procedure here
@CommunityMemberID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

                    SELECT CMM.CommunityMemberID,
                           CMM.Email,
                           CMP.FirstName,
					       CMP.LastName,
						   c.ClientName as CompanyName
						   ,PasswordHashEncoded
						   ,Salt
						   ,C.ClientID
				     FROM 
                           CommunityMemberMaster CMM WITH(NOLOCK)
						   INNER JOIN CommunityMemberProfile CMP WITH (NOLOCK) ON CMP.CommunityMemberID = CMM.CommunityMemberID
						   INNER JOIN CommunityClientMemberTxn CCMT WITH (NOLOCK) ON CCMT.CommunityMemberID = CMM.CommunityMemberID
						   INNER JOIN CommunityClient cc WITH (NOLOCK) ON CC.CommunityClientID = CCMT.CommunityClientID
						   INNER JOIN ClientMaster c WITH (NOLOCK) ON C.ClientID = CC.ClientID
						   WHERE CMM.CommunityMemberID = @CommunityMemberID
             
                 END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

