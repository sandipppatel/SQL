


CREATE PROCEDURE [dbo].[Beta_Usp_App_Career_IU_CandidateEnrollementDocument]
--==============================================================
--Author		:	Surbhi Yadav
--Created ON.	:	08-06-2021
--	Description	: Insert Candidate Enrollement Document
--Parameters	:exec Beta_Usp_App_Career_IU_CandidateEnrollementDocument 1242682,10950505,'test3.pdf','.pdf','application/pdf',NULL
--================================================
	@CandidateID  INT = 0	
	,@SelectionID INT = 0
	,@Year INT = 0
	--,@CandidatePlanTxnID INT = 0
	,@MediaName  varchar(300)=null
	,@FileExtension varchar(10)=null
    ,@MediaType varchar(255)=null
    ,@MediaContent VARBINARY(MAX)=null
	
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		
		IF @MediaContent IS NOT NULL AND @MediaContent <> ''
		BEGIN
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
							(	@MediaContent
								,@MediaType
								,@FileExtension
								,RTRIM(LTRIM(Replace(@MediaName,',','')))
								,@CandidateID
								,@SelectionID
								,GETDATE()
								,@Year
							)	
										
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
								IF @MediaContent IS NOT NULL AND @MediaContent <> ''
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
											,RTRIM(LTRIM(Replace(@MediaName,',','')))
											,@MediaContent
											,'Benefits Enrollment'
											,@FileExtension
											,@MediaType
											,NULL
											,@EmploymentOATXNID
											,@CreatedOrModifiedBy
											,@CreatedOrModifiedBy
											,@CompanyID
											)
									END
								END					
						
						
							
			Declare @RequirementID INT,@CandidatesID INT,@RequirementCode Varchar(100),@CandidateName Varchar(100);
			DECLARE @ToEmail VARCHAR(250)= ''
				,@EmailCC Varchar(250) = '';
				
			SELECT @EmailCC=KeyValue FROM AppConfig WITH(NOLOCK) 
				WHERE KeyText='BenefitEnrollment.EmailCC' 
				AND CompanyID=@CompanyID

			DECLARE @RangamCareerSiteUrl VARCHAR(500), @EmailSubject VARCHAR(1000)= '', @EmailBodyOrg NVARCHAR(MAX)= '';
   --          --SELECT @EmailSubject = TemplateTitle,
   --          --       @EmailBodyOrg = TemplateFile
   --          --FROM TemplateMaster WITH (NOLOCK)
   --          --WHERE TemplateID = 114;

			 SELECT @EmailSubject = ViewName,@EmailBodyOrg = ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath = '/Views/MailTemplate/ConsultantFillEnrollment.cshtml' AND CompanyID = 1


			 Declare @ATTACH AS Beta_AttachmentType;			 
			 
			  
				 INSERT INTO @ATTACH([AttachmentName],[AttachedDocument],[DocumentExtension],[DocumentType])
				 VALUES (@MediaName,@MediaContent,@FileExtension,@MediaType)
			 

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
			 DECLARE @EID TABLE(EID1 INT)

			 INSERT INTO @EID (EID1)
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
					  
				SELECT 'Thank you for submitting the health benefits Enrollment form.' AS Message,1 AS Status, @ID AS CandidateEnrollementConfirmationDocumentID	  							
			END				
		ELSE
		BEGIN
			SELECT 'MediaContent is empty. Please Check' AS Message,0 AS Status	;
		END	 

SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 'something went wrong' AS Message,0 AS Status	;
	END CATCH;
END

GO

