CREATE PROCEDURE [Usp_AI_GetEmailsByClass]
--===========================================================
--Author		: Sandip Patel.
--Updated On	: 08/Jul/2022
--Description	: Get Email body by passing requirement and Email Type
--Parameters	: Exec [Usp_AI_GetEmailsByClass]  'confirm',1246040,46041
--===========================================================
--Change History 
--Sr.No        Name              Date                   Change                Reason 
--1)      Sunil Jadhav        28 july 2022       Added @RequirementID      template body modification for RecruitersName in the end .
--===========================================================
--DECLARE
@ClassName varchar(150) = NULL,
@candidateID int =0,
@RequirementID INT =0
AS
BEGIN
BEGIN TRY
SET NOCOUNT ON
DECLARE @CandidateName varchar (200)=null
SELECT @CandidateName= concat (FirstName ,' ', LastName) from CandidateMaster with (nolock) where CandidateID=@candidateID

DECLARE @emailtemplatebody varchar (max)
SELECT @emailtemplatebody =templatefile from  TemplateMaster with (nolock) where TemplateID=119



DECLARE @RNameTable TABLE (id int primary key identity (1,1) ,RecruitersName varchar (200))
INSERT INTO @RNameTable
SELECT TOP 1 um.DisplayUserName FROM UserMaster UM WITH (NOLOCK) 
INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK)  ON RAT.UserID=um.UserID
INNER JOIN RequirementMaster RM WITH (NOLOCK)  ON RM.RequirementID=RAT.RequirementID
WHERE RAT.RequirementID=@RequirementID
ORDER BY rat.RequirementAssignDate DESC
--select * from @RNameTable

DECLARE @RecruitersName varchar (200)=NULL
SELECT @RecruitersName =RecruitersName from @RNameTable

	SELECT  ETC.TemplateSubject, 
	replace (@emailtemplatebody ,'#EmailBody#',(replace (replace (ETC.TemplateBody,'#CandidateName#',@CandidateName),'#RecruitersName#',@RecruitersName)))as TemplateBody, ETM.TemplateTypeID, TemplateTypeText
		FROM [dbo].EmailClassifierClassTemplate ETC WITH(NOLOCK)
			LEFT JOIN EmailClassifierClassType ETCT  WITH(NOLOCK) ON ETC.EmailClassifierClassTypeID  = ETCT.EmailClassifierClassTypeID
			LEFT JOIN [dbo].TemplateTypeMaster ETM WITH(NOLOCK) ON  ETC.TemplateTypeID = ETM.TemplateTypeID
		WHERE ETCT.EmailClassifierClassTypeText = @ClassName


		SET NOCOUNT OFF;
END TRY
BEGIN CATCH 
	EXEC uspErrorHandling;
END CATCH
END

GO

