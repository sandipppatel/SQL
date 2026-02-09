
CREATE PROCEDURE [Usp_SC_IU_ManageUser]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 14th SEPT 2022
-- Description	: Insert or update user for talent arbor
-- =============================================
@DisplayUserName VARCHAR(100) = NULL,
@Email    VARCHAR(255) = NULL,
@Password VARCHAR(255) = NULL,
@IsActive BIT          = 0,
@Phone    VARCHAR(15)  = NULL,
@Extension VARCHAR(5)   = NULL,
@CompanyID INT=1,
@RoleID INT=0,
@ClientID INT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             DECLARE @NewCreatedID INT
			 DECLARE @OldUserID INT=0
			 SELECT @ClientID=ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID
			 EXEC Usp_SC_IU_UserMaster --40 roleIO for Employer and all user created in SourcePros by Default Employer Role
						@DisplayUserName
						,@Email
						,@Password
						,@IsActive
						,@Phone
						,@Extension
						,@CompanyID
						,@OldUserID OUTPUT

				IF (@OldUserID>0 AND @ClientID>0)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM ManageUserRoleTxn WITH(NOLOCK) WHERE UserID=@OldUserID AND RoleID=@RoleID)
							BEGIN
								INSERT INTO ManageUserRoleTxn(UserID,RoleID,ClientID)
								VALUES(@OldUserID,@RoleID,@ClientID)
							END
					END 
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

