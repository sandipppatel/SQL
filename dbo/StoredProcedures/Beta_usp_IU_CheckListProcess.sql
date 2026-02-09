CREATE PROCEDURE [Beta_usp_IU_CheckListProcess]
-- =============================================
-- Author :Sweta Rana
-- Create date	:26-2-2019
-- Description	: Insert or update CheckList Process
/* 
	Parameters	: Exec [Beta_usp_IU_CheckListProcess] 
					 @ProcessID = 3
				,@ProcessName = 'Process 12'
				,@CompanyID=1
*/
-- =============================================
	 @ProcessID INT = 0
	,@ProcessName VARCHAR(200) = NULL
	,@DisplayOrder INT =0
	,@ProcessViewFile  Varchar(200)=NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@ProcessName<>''
			AND @ProcessName is not null)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM CheckListProcessMaster WITH (NOLOCK)
						WHERE ProcessID = @ProcessID
						)
					)
			BEGIN
				INSERT INTO [dbo].CheckListProcessMaster (ProcessName,DisplayOrder,ProcessViewFile,CompanyID)
				VALUES (RTRIM(LTRIM(@ProcessName)),@DisplayOrder,@ProcessViewFile,@CompanyID)

				SET @ID = IDENT_CURRENT('CheckListProcessMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CheckListProcessMaster
				SET ProcessName = RTRIM(LTRIM(@ProcessName))
				,DisplayOrder=@DisplayOrder
				,ProcessViewFile=@ProcessViewFile
				,CompanyID=@CompanyID
				WHERE CompanyID=@CompanyID 
				AND  ProcessID = @ProcessID

				SET @ID = @ProcessID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

