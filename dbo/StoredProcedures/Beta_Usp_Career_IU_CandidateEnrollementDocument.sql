


CREATE PROCEDURE [dbo].[Beta_Usp_Career_IU_CandidateEnrollementDocument]
--================================================
--	Author		: Shailesh Desai
--	Created On	: 27/JAN/2021
--	Description	: Insert Candidate Enrollement Document
/*
	Parameters	:exec Beta_Usp_Career_IU_CandidateEnrollementDocument 			
*/
--================================================
	@CandidateID  INT = 0	
	,@FileContent varbinary(max)=null
	,@FileType varchar(255)=null
	,@FileExtension varchar(10)=null
	,@FileName  varchar(300)=null	
	,@SelectionID INT = 0
	,@Year INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		
							INSERT INTO [dbo].CandidateEnrollementConfirmationDocuments
							(	FileDocument
								,FileType
								,FileExtension
								,FileName
								,CandidateID
								,SelectionID
								,CreatedDate
								,Year
							)
							VALUES
							(	@FileContent
								,@FileType
								,@FileExtension
								,RTRIM(LTRIM(Replace(@FileName,',','')))
								,@CandidateID
								,@SelectionID
								,GETDATE()
								,@Year)
										
							SET @ID = IDENT_CURRENT('CandidateEnrollementConfirmationDocuments')	

							
							DECLARE @ContractTypeID INT=0
							DECLARE @CreatedOrModifiedBy INT=55
							DECLARE @CompanyID INT=1
							DECLARE @EmploymentOATXNID INT=0
							DECLARE @ClientID INT=0


							SELECT @ClientID=RM.ClientID
								,@EmploymentOATXNID=eTxn.EmploymentOATXNID
								,@ContractTypeID=OAM.ContractTypeID FROM Selection S WITH(NOLOCK)
							INNER JOIN MultipleSelection MS WITH(NOLOCK)
								ON s.SelectionID=MS.SelectionID
							INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
								ON oTxn.MultipleSelectionID=Ms.MultipleSelectionID
							INNER JOIN EmploymentOfferAcceptedTXN eTxn WITH(NOLOCK)
								ON eTxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
							INNER JOIN RequirementMaster RM WITH(NOLOCK)
								ON RM.RequirementID=S.RequirementID
							INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)
								ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID								
							WHERE MS.ActionTaken=7
							AND S.SelectionID=@SelectionID

							IF @EmploymentOATXNID>0 
								BEGIN
									INSERT INTO [dbo].ClientHiringDocument(ClientID
									,ContractTypeID
									,IsDocumentVerified
									,HiringDocumentName
									,HiringDocument
									,HiringDocumentLabel
									,DocumentExtension
									,DocumentType
									,ClientDocumentOnContractID
									,EmploymentOATXNID
									,CreatedBy
									,ModifiedBy
									,CompanyID
									)  
									VALUES(@ClientID
									,@ContractTypeID
									,0
									,RTRIM(LTRIM(Replace(@FileName,',','')))
									,@FileContent
									,'Benefits Enrollment'
									,@FileExtension
									,@FileType
									,NULL
									,@EmploymentOATXNID
									,@CreatedOrModifiedBy
									,@CreatedOrModifiedBy
									,@CompanyID
									)
								END					
						
						
							
			Declare @RequirementID INT,@CandidatesID INT,@RequirementCode Varchar(100),@CandidateName Varchar(100);
			DECLARE @ToEmail VARCHAR(250)= ''
				,@EmailCC Varchar(250) = '';

			SELECT @EmailCC=KeyValue FROM AppConfig WITH(NOLOCK) 
				WHERE KeyText='BenefitEnrollment.EmailCC' 
				AND CompanyID=@CompanyID


			DECLARE @RangamCareerSiteUrl VARCHAR(500), @EmailSubject VARCHAR(1000)= '', @EmailBodyOrg NVARCHAR(MAX)= '';
             --SELECT @EmailSubject = TemplateTitle,
             --       @EmailBodyOrg = TemplateFile
             --FROM TemplateMaster WITH (NOLOCK)
             --WHERE TemplateID = 114;

			 SELECT @EmailSubject = ViewName,@EmailBodyOrg = ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath = '/Views/MailTemplate/ConsultantFillEnrollment.cshtml' AND CompanyID = 1


			 Declare @ATTACH AS Beta_AttachmentType;			 
			 
			 INSERT INTO @ATTACH([AttachmentName],[AttachedDocument],[DocumentExtension],[DocumentType])
			 VALUES (@FileName,@FileContent,@FileExtension,@FileType)

			 Select @RequirementID = SS.RequirementID
					,@CandidatesID = SS.CandidateID
					,@RequirementCode = RM.RequirementCode
					,@CandidateName = isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') 
					,@ToEmail = CM.Email
			From Selection SS WITH(NOLOCK)
			 Inner Join CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID
			 Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = SS.RequirementID
			 WHERE SS.SelectionID = @SelectionID
			 
			 SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#CandidateName#', ISNULL(@CandidateName,''));
			 
			 EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
					  @FromEmailID = 1,
					  @EmailTo = @ToEmail,
					  @CCTo = @EmailCC,
					  @EmailSubject = @EmailSubject,
					  @EmailBody = @EmailBodyOrg,
					  @EmailSentTypeID = 1,
					  @CandidateID = @CandidateID,
					  @RequirementID = @RequirementID,
					  @UserID = 55,
					  @EmailReceiveFromSvcID = NULL,
					  @EmailStatusID = NULL,
					  @IsInstantMail = 0,
					  @CompanyID = 1,
					  @ATTACH = @ATTACH; 
					  
					  SELECT @ID							
									
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 0;
	END CATCH;
END

GO

