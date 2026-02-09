
CREATE PROCEDURE [Usp_SC_Get_ForgotPasswordToken]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	2 Apr 2021
-- Description:	Get data by token to check expiry and allow against token
-- =============================================
-- Add the parameters for the stored procedure here
@Token NVARCHAR(2000) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             IF @Token IS NOT NULL
                AND @Token <> ''
                 BEGIN
                     SELECT Email,
					   Token,
                            CreatedDate
                     FROM EmailForgotPasswordToken WITH (NOLOCK)
                     WHERE Token = @Token;
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

