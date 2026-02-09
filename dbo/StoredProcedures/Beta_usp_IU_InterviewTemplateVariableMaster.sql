
CREATE PROCEDURE [Beta_usp_IU_InterviewTemplateVariableMaster]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 05/14/2021
	-- Description	: Insert or update ClientInterviewTemplate for individual 
	-- =============================================
@InterviewTemplateVariableID INT=0
,@TemplateVariableText VARCHAR(150)=NULL
,@TemplateVariableValue VARCHAR(150)=NULL
,@CompanyID TINYINT=0
,@TemplateType INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

				IF (@InterviewTemplateVariableID=0)
					BEGIN
						INSERT INTO [dbo].InterviewTemplateVariableMaster (TemplateVariableText
						,TemplateVariableValue
						,CompanyID
						,TemplateType)
						VALUES (@TemplateVariableText
							,@TemplateVariableValue
							,@CompanyID
							,@TemplateType
							)

						SET @ID=  IDENT_CURRENT('InterviewTemplateVariableMaster')						
					END				
				ELSE
					BEGIN
						UPDATE InterviewTemplateVariableMaster
							SET  TemplateVariableText=@TemplateVariableText
							,TemplateVariableValue=@TemplateVariableValue	
							,TemplateType=@TemplateType						
						WHERE  InterviewTemplateVariableID=@InterviewTemplateVariableID
						SET @ID=@InterviewTemplateVariableID
					END
			
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

