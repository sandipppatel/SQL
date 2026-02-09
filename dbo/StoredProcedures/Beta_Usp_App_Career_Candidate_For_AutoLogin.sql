CREATE PROCEDURE [Beta_Usp_App_Career_Candidate_For_AutoLogin] 
--=============================================================================
--Author		:	SURBHI YADAV
--Created ON.	:	1/13/2021
--Description :	Candidate login auto from profile update email
--Parameter	:	exec [Beta_Usp_App_Career_Candidate_For_AutoLogin]
--===========================================================================
@CandidateID INT=0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 DECLARE @Email    NVARCHAR(255) = NULL
			 DECLARE @Password NVARCHAR(100) = NULL

			 SELECT @Email=Email,@Password=password from CandidateMaster WITH(NOLOCK) WHERE CandidateID=@CandidateID

             EXEC [dbo].[Beta_Usp_Career_Candidate_ResumeByEmailOrPassword] @Email,@Password
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

