
CREATE PROCEDURE [Beta_usp_Get_QuestionDetails]
-- =============================================
--	Author : Shailesh Desai	
-- Create date : 01-Sept-2020
-- Description : Get Question Details
-- =============================================	
@QuestionID INT=NULL
,@CompanyID TINYINT = NULL	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;		

		SELECT QuestionID
				,QuestionText
				,QuestionTypeID
				,CategoryID
				,CompanyID
				,IsActive
				,SelectedJobTitle = (SELECT STUFF((SELECT ',' + Convert(VARCHAR(MAX),QJT.JobTitleID)
								FROM QuestionJobTitleTxn QJT WITH (NOLOCK)
								LEFT OUTER JOIN QuestionBank QBB WITH (NOLOCK) 
									ON QJT.QuestionID = QBB.QuestionID								
								WHERE QJT.QuestionID = @QuestionID
								FOR XML PATH('')),1,1,''))
				,JobTitleText = (SELECT STUFF((SELECT ',' + Convert(VARCHAR(MAX),JM.JobTitleText)
								FROM QuestionJobTitleTxn QJT WITH (NOLOCK)
								INNER JOIN QuestionBank QBB WITH (NOLOCK) 
									ON QJT.QuestionID = QBB.QuestionID	
								INNER JOIN JobTitleMaster JM WITH (NOLOCK) 
									ON JM.JobTitleID = QJT.JobTitleID
								WHERE QJT.QuestionID = @QuestionID
								FOR XML PATH('')),1,1,''))
		FROM QuestionBank QB WITH(NOLOCK)
		WHERE QuestionID = @QuestionID 
				AND CompanyID=@CompanyID
		ORDER BY NEWID()

		SELECT QuestionChoicesID
				,QuestionID
				,IsRightChoice
				,Choice
				,CompanyID 
		FROM QuestionChoices WITH(NOLOCK)
		WHERE QuestionID = @QuestionID

	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

