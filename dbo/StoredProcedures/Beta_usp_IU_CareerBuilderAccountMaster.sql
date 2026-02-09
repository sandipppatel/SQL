CREATE PROCEDURE [Beta_usp_IU_CareerBuilderAccountMaster]
-- =============================================
-- Author		: Kruti Tur
-- Create date	: 07-09-2023
-- Description	: Insert/update dbo.CareerBuilderAccountMaster
-- Parameters	: Exec [Beta_usp_IU_CareerBuilderAccountMaster] 					
-- =============================================
-- Parameters for CountryMaster Table   
 @CareerBuilderAccountID int =0 
,@UserEmail varchar(100) = NULL
,@Password varchar(100) = NULL
 ,@IsActive bit=0
 ,@UserID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.CareerBuilderAccountMaster  Table    ---- */
			IF( @CareerBuilderAccountID=0 OR
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.CareerBuilderAccountMaster WITH(NOLOCK)
						WHERE CareerBuilderAccountID = @CareerBuilderAccountID
					)
				) 
				BEGIN  
				
				if (
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.CareerBuilderAccountMaster WITH(NOLOCK)
						WHERE [UserEmail] = @UserEmail
					)
				)
				
				begin 
				------------  Insert 
					INSERT INTO [dbo].[CareerBuilderAccountMaster]
						 ([UserEmail],[Password] ,[IsActive],[CreatedBy],[CreatedDate])
					 VALUES(
						RTRIM(LTRIM( @UserEmail)),
						RTRIM(LTRIM( @Password)) ,@IsActive,@UserID,GETDATE())
					
					SET @ID = IDENT_CURRENT('CareerBuilderAccountMaster')
				END 

				ELSE 
				BEGIN
				SET @ID = 0
				end 
				 
							   
				END
			ELSE
				BEGIN

				IF (
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.CareerBuilderAccountMaster WITH(NOLOCK)
						WHERE [UserEmail] = @UserEmail
					)
					)
					BEGIN 
					UPDATE [dbo].CareerBuilderAccountMaster
					   SET UserEmail = RTRIM(LTRIM( @UserEmail))
							,[Password] =RTRIM(LTRIM(@Password))
							--,IsActive= @UserID
							,ModifiedBy =@UserID
							,ModifiedDate = GETDATE()
					 WHERE CareerBuilderAccountID= @CareerBuilderAccountID
					 
					 SET @ID = @CareerBuilderAccountID
					 END
					 ELSE 
				BEGIN
				SET @ID = 0
				end 
				END	
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

