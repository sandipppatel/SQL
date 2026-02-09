
CREATE PROCEDURE[Usp_SC_SaveContactMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	11/26/2021
-- Description:	To insert contact-us information from sourceconnect
--Modified By : Sunil Patel 
--Modified Date : 17th March 2022
-- Modified by aravindhan On 10-Oct-2023 removed @ContactUs UserType ID paramter
-- =============================================
-- Add the parameters for the stored procedure here

@FullName         VARCHAR(100)  = NULL,
@FirstName         VARCHAR(100)  = NULL,
@LastName         VARCHAR(100)  = NULL,
@EmailAddress     VARCHAR(255)  = NULL,
@Message          VARCHAR(1000) = NULL,
@PhoneNo          VARCHAR(15)   = NULL,
@IsEmployer       BIT           = 0,
@OrganizationName VARCHAR(100)  = NULL,
@TenantId AS INT = NULL,
@ContactUsCategoryID AS INT = NULL,
@City NVARCHAR(100)  = NULL,
@State NVARCHAR(100)  = NULL,
@Country NVARCHAR(100)  = NULL,
@ZipCode NVARCHAR(100)  = NULL,
@Address NVARCHAR(200)  = NULL,
@ContactUsReasonID  AS INT = NULL,
@CompanyUserTypeID AS INT = NULL,
@CompanyUserTypeText NVARCHAR(100)  = NULL

AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             BEGIN TRANSACTION;
             INSERT INTO ContactUsMaster(FullName,EmailAddress,Message,CreatedDate,PhoneNo,IsEmployer,OrganizationName,TenantId,ContactUsCategoryID,City,State,Country,ZipCode,Address,ContactUsReasonID)
             VALUES
             (@FullName,
              @EmailAddress,
              @Message,
              GETDATE(),
              @PhoneNo,
              @IsEmployer,
              @OrganizationName,
			  @TenantId,
			  @ContactUsCategoryID,
			  @City,
			 @State,
			 @Country,
			 @ZipCode,
			 @Address,
			 @ContactUsReasonID			 
             );
             COMMIT TRANSACTION;
             SELECT IDENT_CURRENT('ContactUsMaster');
			 Exec Usp_SC_SendContactUsEmail 
					@FirstName,         
					@LastName,        
					@EmailAddress,     
					@Message,          
					@PhoneNo,        
					@OrganizationName,
					@Address,
					@ContactUsReasonID, 
					@CompanyUserTypeID,
					@CompanyUserTypeText 
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

