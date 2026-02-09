
CREATE PROCEDURE [Beta_Usp_Career_IU_SIA_EventContactForm]
-- =============================================
-- Author : Apeksha Patel
-- Create date : 29-Aug-2019
-- Description : Insert/update SIA Event contact form
-- EXEC [Beta_Usp_Career_IU_SIA_EventContactForm]
-- =============================================
	@SIAEventContactMasterID INT = 0
	,@FirstName VARCHAR(50) = NULL
	,@LastName VARCHAR(50) = NULL
	,@Email VARCHAR(255) = NULL
	,@Mobile VARCHAR(15) = NULL
	,@SIAEventMoreAbout VARCHAR(200) = NULL
	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0
		 IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [SIAEventContactMaster] WITH (NOLOCK)
                           WHERE SIAEventContactMasterID = @SIAEventContactMasterID
                       ))
			 BEGIN
					  
				INSERT INTO [dbo].[SIAEventContactMaster] (					
					FirstName					
					,LastName					
					,Email					
					,Mobile					
					,SIAEventMoreAbout
					,CreatedDate					
					)
				VALUES (					
					RTRIM(LTRIM(@FirstName))					
					,RTRIM(LTRIM(@LastName))					
					,RTRIM(LTRIM(LOWER(@Email)))					
					,@Mobile	
					,@SIAEventMoreAbout								
					,GETDATE()					
					)
					SET @ID = IDENT_CURRENT('[SIAEventContactMaster]')

			 END;
			
			ELSE
			BEGIN
			 UPDATE [dbo].[SIAEventContactMaster]
                               SET
                                   FirstName = @FirstName,
                                   LastName = @LastName,
                                   Email = @Email,
                                   Mobile = @Mobile,
								   SIAEventMoreAbout = @SIAEventMoreAbout,
								   ModifiedDate = GETDATE()
                         WHERE SIAEventContactMasterID = @SIAEventContactMasterID
                          SET @ID = @SIAEventContactMasterID;
			END;	
		SELECT @ID

		SET NOCOUNT OFF;

	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

