

CREATE PROCEDURE [Beta_usp_IU_CheckListSubProcessMaster]
-- =============================================
-- Author : Sweta Rana
-- Create date	: 26-2-2019
-- Description	: Insert or update Check list for individual 
/*
	Parameters	: Exec [Beta_usp_IU_CheckListSubProcessMaster] 
				@SubProcessID=0,
				@SubProcessName='',
				@IsNotes=0,
				@IsAttachment=0,
				@IsEmail=0,
				@IsReceivedYN=0,
				@ProcessID=0,
				@CompanyID=1
		
				  
*/
-- =============================================
	@SubProcessID INT = 0
	,@SubProcessName VARCHAR(500) = NULL
	,@IsNotes BIT = 0
	,@IsAttachment BIT = 0
	,@IsEmail BIT = 0
	,@IsReceivedYN BIT = 0
	,@ProcessID INT = 0
	,@CompanyID TINYINT=NULL
	,@HeadSubProcessID INT =NULL
	,@InputTypeID INT=NULL,
	@ViewPath VARCHAR(MAX)=NULL,
	@ViewName VARCHAR(100)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT

		IF (@SubProcessName<>''
			AND @SubProcessName is not null)
	BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM CheckListSubProcessMaster WITH (NOLOCK)
						WHERE SubProcessID = @SubProcessID
						)
					)
			BEGIN
				INSERT INTO [dbo].CheckListSubProcessMaster (SubProcessName,ProcessID,IsNotes,IsAttachment,IsEmail,IsReceivedYN,CompanyID,HeadSubProcessID,SubProcessViewFile,SubProcessViewName,InputTypeID)
				VALUES (RTRIM(LTRIM(@SubProcessName)),@ProcessID,@IsNotes,@IsAttachment,@IsEmail,@IsReceivedYN,@CompanyID,@HeadSubProcessID,@ViewPath,@ViewName,@InputTypeID)

				SET @ID = IDENT_CURRENT('CheckListSubProcessMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CheckListSubProcessMaster
				SET SubProcessName = RTRIM(LTRIM(@SubProcessName))
				,ProcessID=@ProcessID
				,IsNotes=@IsNotes
				,IsAttachment=@IsAttachment
				,IsEmail=@IsEmail
				,IsReceivedYN=@IsReceivedYN
				,CompanyID=@CompanyID
				,HeadSubProcessID=@HeadSubProcessID
				,SubProcessViewFile=@ViewPath
				,SubProcessViewName=@ViewName
				,InputTypeID=@InputTypeID
				WHERE CompanyID=@CompanyID  
				AND SubProcessID=@SubProcessID 
				
				

				SET @ID = @ProcessID
			END
		END

		SELECT @ID;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

