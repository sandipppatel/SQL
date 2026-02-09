
CREATE PROCEDURE[Usp_SC_U_UserPassword]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 12/24/2021
-- Description	: Update Password
-- EXEC command	: EXEC [Usp_SC_U_UserPassword] 'gvgvgvjhvyuvyufvllkhA==','abc@rangam.com'
-- =============================================	
@Email VARCHAR(150) = NULL,
@PasswordHashEncoded NVARCHAR(4000) = NULL,
@Salt AS VARBINARY(32) = NULL

AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             	 
		BEGIN TRANSACTION;	    
		 IF(@Email IS NOT NULL)-- AND @Password IS NOT NULL)
			  BEGIN
				   IF EXISTS(SELECT 1 FROM UserMaster WITH (NOLOCK) WHERE UserEmail = @Email)
					  BEGIN  
					    UPDATE [dbo].UserMaster  
							SET PasswordHashEncoded = @PasswordHashEncoded
							,Salt = @Salt
							--Password = @Password  
							WHERE UserEmail = @Email;
					  END;    
				    IF EXISTS(SELECT 1 FROM CommunityMemberMaster WITH (NOLOCK) WHERE Email = @Email)
						BEGIN                    				                             
							UPDATE [dbo].CommunityMemberMaster 
							SET PasswordHashEncoded = @PasswordHashEncoded
								,Salt = @Salt  
							WHERE Email = @Email;
						END; 					
			   END;                                                      	
	    COMMIT TRANSACTION;	
		 SELECT 1 AS Success
	 SET NOCOUNT OFF;	
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END;

GO

