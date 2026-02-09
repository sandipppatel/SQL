CREATE PROCEDURE [Beta_usp_Get_CheckListSubProccessDetails]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 22-3-2019
	-- Description	: Check List Sub Process for individual ProcessID
	--Parameters	:	EXEC Beta_usp_Get_CheckListSubProccessDetails 1,1,3,0
	-- =============================================
	@CompanyID tinyint=1
	,@ProcessID INT = 0
	,@SubProccessID INT=0
	,@ClientID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		-- Subprocess details
		SELECT ProcessID,
			SubProcessName	as SubProccessName
			,SubProcessID
			,SubProcessViewFile
			,SubProcessViewName
			,InputTypeID
			,SurveyInputTypeName as InputTypeName
			,Answer as RadioAnswer
			,RepliedWithOtherText
			,IsAttachment as IsAttachment
			,IsEmail as IsEmail
			,CheckListProcessTXNID
			,COUNT(0) over() AS TotalCount
			,CA.MainAddress	
		FROM 		
			CheckListSubProcessMaster CSP
			LEFT JOIN CheckListProcessTXN Ctxn
			ON CSP.SubProcessID=Ctxn.CheckListSubProcessID
			AND Ctxn.ClientID=@ClientID
			JOIN SurveyInputTypes SI ON
			CSP.InputTypeID=SI.SurveyInputTypeID
			LEFT OUTER JOIN ClientAddressTxn catxn  WITH (NOLOCK) 
			ON catxn.ClientID = @ClientID
		LEFT OUTER JOIN Beta_vw_AddressDetail CA  WITH (NOLOCK) 
			ON CA.AddressID= catxn.AddressID
		WHERE
		    ProcessID=@ProcessID
			AND CSP.HeadSubProcessID=@SubProccessID
			--AND ClientID=@ClientID
		
		----Attachment
		SELECT 
			CheckListAttachmentID as ClientGeneralDocumentID,
			AttachmentName as FileName,
			AttachedDocument as FileDocument,
			DocumentExtension as FileExtension,
			DocumentType as FileType,
			CreatedModifiedDate as CreatedDate
		FROM CheckListAttachment cla WITH(NOLOCK) JOIN CheckListProcessTXN ctxn WITH(NOLOCK)
			ON cla.CheckListProcessTXNID=ctxn.CheckListProcessTXNID
			JOIN CheckListSubProcessMaster CSP
			ON CSP.SubProcessID=ctxn.CheckListSubProcessID
			WHERE ClientID=@ClientID
			AND CSP.HeadSubProcessID=@SubProccessID

		--Email data  if Any
		SELECT 
			EmailTo
			,EmailSubject
			,EmailSentDate 
			FROM EmailToCandidate EC
			JOIN CheckListProcessTXN Ctxn
			ON EC.EmailToCandidateID=Ctxn.EmailToCandidateID
			WHERE Ctxn.HeadSubProcessID=@SubProccessID
			AND Ctxn.ClientID=@ClientID

		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

