
CREATE PROCEDURE [dbo].[Usp_SC_IsUserExist_ByEmail]
-- =============================================
-- Author		: Vaibhavi Raval
-- Create date	: 11/19/2019
-- Description	: Check community member or User or candidate exists
-- Tables		: CommunityMemberMaster, UserMaster, CandidateMaster
-- Parameters	:EXEC [dbo].[Usp_Comm_Get_CheckUserEmail] abc@email1.com 1	
-- =============================================
-- Modified By  : Abhishek Kumar Dubey
-- Modified Date: 01/20/2026
-- Update		: Changed Condition for SupportProvider, Before: We check email in [CommunityMemberMaster] | Now: We check in UserMaster.
-- =============================================
@UserEmail    VARCHAR(150) = NULL,
@UserType INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@UserEmail IS NOT NULL AND @UserType > 0)
                 BEGIN
                     BEGIN TRANSACTION;
				 IF(@UserType = 2)
				 BEGIN
				    SELECT CMM.Email AS UserEmail, Rtrim(CONCAT(CMP.FirstName, ' ' + CMP.LastName)) AS DisplayUserName,CMM.CommunityMemberID,CMM.CommunityMemberTypeID
					FROM [dbo].[CommunityMemberMaster] CMM WITH (NOLOCK)
					INNER JOIN [dbo].[CommunityMemberActivation] CMA WITH (NOLOCK) ON CMM.CommunityMemberID = CMA.CommunityMemberID
					INNER JOIN [dbo].[CommunityMemberProfile] CMP WITH (NOLOCK) ON CMM.CommunityMemberID = CMP.CommunityMemberID
					WHERE CMM.Email = @UserEmail AND CMA.IsActive = 1;
				 END
				 ELSE IF(@UserType = 1 OR @UserType = 3)
                     BEGIN
				    SELECT UM.UserEmail AS UserEmail, UM.DisplayUserName AS DisplayUserName
					FROM [dbo].[UserMaster] UM WITH (NOLOCK)
					WHERE UM.UserEmail = @UserEmail AND UM.IsActive = 1;
				 END
				 ELSE IF(@UserType = 4)
                     BEGIN
				    SELECT CM.Email AS UserEmail, Rtrim(CONCAT(CM.FirstName, ' ' + CM.LastName)) AS DisplayUserName,CandidateID
					FROM [dbo].[CandidateMaster] CM WITH (NOLOCK)					
					WHERE CM.Email = @UserEmail;					
				 END
                     COMMIT TRANSACTION;
                 END;
             SELECT @ID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

