CREATE PROCEDURE [Beta_usp_IU_TalentPoolContactMaster]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 04/08/2021
-- Description	: Insert or update TalentPoolContactMaster for individual 
-- =============================================
@TalentPoolContactID INT=0
,@FirstName VARCHAR(50)=NULL
,@LastName VARCHAR(50)=NULL
,@Phone VARCHAR(20)=NULL
,@Email VARCHAR(255)=NULL
,@Password VARCHAR(250)=NULL
,@IsActive BIT = 0
,@CompanyID  TINYINT = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             --DECLARE @ID INT
            DECLARE @NewCreatedID INT, @OldEmail VARCHAR(255)= NULL;
			DECLARE @RoleID INT=41
            IF NOT EXISTS( SELECT 1
                  FROM TalentPoolContactMaster WITH (NOLOCK)
                  WHERE TalentPoolContactID = @TalentPoolContactID
                 )
				BEGIN
					INSERT INTO [dbo].TalentPoolContactMaster
					(FirstName
					,LastName
					,Phone
					,Email
					,Password
					,CreatedDate					
					,CompanyID
					,RoleID
					,IsVerify
					,IsActive
					 )
					 VALUES
					 (@FirstName
					,@LastName
					,@Phone
					,@Email
					,@Password
					,GETDATE()
					,@CompanyID
					,@RoleID
					,0
					,@IsActive
					 );
                    SET @NewCreatedID = IDENT_CURRENT('TalentPoolContactMaster');
				END
			ELSE
				BEGIN
					UPDATE [dbo].TalentPoolContactMaster
						SET
						FirstName=@FirstName
						,LastName=@LastName
						,Phone=@Phone
						,Email=@Email
						,IsActive=@IsActive								
						,ModifiedDate=GETDATE()								
						WHERE TalentPoolContactID= @TalentPoolContactID;
                        SET @NewCreatedID = @TalentPoolContactID;
				END
             SELECT @NewCreatedID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

