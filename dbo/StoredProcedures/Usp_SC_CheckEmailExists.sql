
CREATE PROCEDURE [Usp_SC_CheckEmailExists] 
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
                 IF NOT EXISTS
                 (
                     SELECT 1
                     FROM UserMaster WITH (NOLOCK)
                     WHERE UserEmail = @Email
                 )                   
                     BEGIN
                         SELECT 0;
                     END;
                 ELSE
                     BEGIN
                         SELECT 2;
                     END;
             END;
         ELSE
             BEGIN
                 IF NOT EXISTS
                 (
                     SELECT 1
                     FROM CandidateMaster WITH (NOLOCK)
                     WHERE Email = @Email
                 )                 
                     BEGIN
                         SELECT 0;
                     END;
                 ELSE
                     BEGIN
                         SELECT 2;
                     END;
             END;
     END;

GO

