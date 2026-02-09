CREATE PROCEDURE [Beta_Usp_IU_ForgotPasswordToken]
-- =============================================
-- Author:		Shailesh Desai
-- Create date:	24 March 2023
-- Description:	Save Token against email for forgot password
-- =============================================
-- Add the parameters for the stored procedure here    
@Email           VARCHAR(255)   = NULL,
@Token           NVARCHAR(2000) = NULL,
@TokenCreateDate DATETIME       = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             IF @Email IS NOT NULL
                AND @Email <> ''
                AND NOT EXISTS
             (
                 SELECT 1
                 FROM EmailForgotPasswordToken WITH (NOLOCK)
                 WHERE Email = @Email
             )
                 BEGIN
                     INSERT INTO EmailForgotPasswordToken
                     (Email,
                      Token,
                      CreatedDate
                     )
                     VALUES
                     (@Email,
                      @Token,
                      @TokenCreateDate
                     );
                 END;
             ELSE
                 BEGIN
                     UPDATE EmailForgotPasswordToken
                       SET
                           Token = @Token,
                           CreatedDate = @TokenCreateDate
                     WHERE Email = @Email;
                 END;
             SELECT 1;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 0;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

