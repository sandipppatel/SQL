
-- =============================================
-- Author:		Aravindhan. R
-- Create date: 27-12-2021
-- Description:	Check user Email Verified
-- EXEC command : [Usp_SC_CheckEmailVerified] 'aravindhan@rangam.com', 1
-- =============================================
CREATE PROCEDURE [Usp_SC_CheckEmailVerified] 
-- Add the parameters for the stored procedure here
@Email VARCHAR(250) = NULL,
@Flag  INT          = 1
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         IF @Flag = 1
             BEGIN
                 IF EXISTS
                 (
                     SELECT 1
                     FROM CandidateAppVerification WITH (NOLOCK)
                     WHERE VerificationEmail = @Email and IsVerify = 1
                 )                   
                     BEGIN
                         SELECT 2;
                     END;
                 ELSE
                     BEGIN
                         SELECT 0;
                     END;
             END;
         
            
     END;

GO

