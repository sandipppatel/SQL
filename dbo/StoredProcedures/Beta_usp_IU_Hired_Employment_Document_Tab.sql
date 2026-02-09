CREATE PROCEDURE [Beta_usp_IU_Hired_Employment_Document_Tab]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 02/27/2019
-- Description	: Insert/update Usp_IU_HiredCandidateCHKList
-- Parameters	: Exec [Beta_usp_IU_Hired_Employment_Document_Tab] 
-- Update by	: Shailesh Desai on 27 March 2023 - Change password to password hash for security : feedback by Pfizer
-- =============================================
 @EmploymentOATXNID	INT=0
 ,@IsLoginCreated  BIT =0
 ,@IsFieldGlass  BIT =0
 ,@IsEverified  BIT =0
 ,@IsInsured  BIT =0
 ,@IsID  BIT =0
 ,@IsChecked  BIT =0
 ,@StartDate DATETIME=NULL
 ,@EndDate  DATETIME=NULL
 ,@Comment VARCHAR(1000)=NULL
 ,@EmailBoardingComment VARCHAR(300)=NULL
 ,@CreatedOrModifiedBy INT=0
 ,@CompanyID TINYINT=0
 ,@UserName	VARCHAR(250)=NULL
 ,@PassWord  varchar(50)=NULL
 ,@PasswordHashEncoded NVARCHAR(2048) = NULL
 ,@Salt	VARBINARY(32)	= NULL
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;
	IF (@EmploymentOATXNID<>0)
		BEGIN
			IF(NOT EXISTS (SELECT 1 FROM dbo.[HiredCandidateCHKList] WITH (NOLOCK) 
					WHERE  EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID)) 
				BEGIN   ------------  Insert 
					INSERT INTO [dbo].[HiredCandidateCHKList]
						(StartDate
						,EndDate
						,Comment
						,IsLoginCreated
						,IsFieldGlass
						,IsChecked
						,IsInsured
						,IsEverified
						,IsID
						,EmailBoardingComment
						,EmploymentOATXNID
						,CompanyID
						,UserName
						,PassWord
						,PasswordHashEncoded
						,Salt)
					VALUES
						(@StartDate,
						@EndDate, 
						@Comment,
						@IsLoginCreated, 
						@IsFieldGlass,
						@IsChecked, 
						@IsInsured,
						@IsEverified,
						@IsID, 
						@EmailBoardingComment, 
						@EmploymentOATXNID
						,@CompanyID
						,@UserName
						,@PassWord
						,@PasswordHashEncoded
						,@Salt)
				END
			ELSE
				BEGIN
					UPDATE [dbo].[HiredCandidateCHKList]
						SET StartDate=@StartDate
							,EndDate=@EndDate
							,Comment=@Comment
							,IsLoginCreated=@IsLoginCreated
							,IsFieldGlass=@IsFieldGlass
							,IsChecked=@IsChecked
							,IsInsured=@IsInsured
							,IsEverified=@IsEverified
							,IsID=@IsID
							,EmailBoardingComment=@EmailBoardingComment
							,UserName = @UserName
							,PassWord = @PassWord
							,PasswordHashEncoded = @PasswordHashEncoded
							,Salt = @Salt
						WHERE EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
				END
		END			
		 
     SELECT @EmploymentOATXNID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

