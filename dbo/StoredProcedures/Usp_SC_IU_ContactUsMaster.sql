
CREATE PROCEDURE[Usp_SC_IU_ContactUsMaster]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	11/06/2017
-- Description:	To insert contact-us page from sourceabled web site
-- Update: By Vaibhavi - added @OrganizationName field
-- Parameters: Usp_SC_IU_ContactUsMaster 'Test', 'test@test.com', 'Testing', '4568135789', 0, 'Test Orgaization', NULL
-- =============================================
-- Add the parameters for the stored procedure here
@FullName         VARCHAR(100)  = NULL,
@EmailAddress     VARCHAR(255)  = NULL,
@Message          VARCHAR(1000) = NULL,
@PhoneNo          VARCHAR(15)   = NULL,
@IsEmployer       BIT           = 0,
@OrganizationName VARCHAR(100)  = NULL,
@TenantId AS INT = NULL,
@CategoryId AS INT = 0,
@QuestionId AS INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             BEGIN TRANSACTION;
             INSERT INTO ContactUsMaster (FullName, EmailAddress, [Message], CreatedDate, PhoneNo, IsEmployer, OrganizationName, TenantId, CategoryId, QuestionId)
             VALUES
             (@FullName,
              @EmailAddress,
              @Message,
              GETDATE(),
              @PhoneNo,
              @IsEmployer,
              @OrganizationName,
			  @TenantId,
			  @CategoryId,
			  @QuestionId
             );
             COMMIT TRANSACTION;
             SELECT IDENT_CURRENT('ContactUsMaster');
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

