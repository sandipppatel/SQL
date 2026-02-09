CREATE PROCEDURE [Beta_usp_IU_OnBoardingStatusTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/11/2019
-- Description	: Insert or update OnBoardingStatusTxn for individual by OfferAcceptedID

-- Updated By sweta rana - 30 june 2022
-- send an email for Audit review -- new satus added on the page
-- =============================================
@OfferAcceptedID INT = 0
,@OnBoardingStatusID INT = 0
,@CreatedOrModifiedBy INT = 0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@CreatedOrModifiedBy <> 0
				AND @OnBoardingStatusID <> 0
				AND @OnBoardingStatusID IS NOT NULL
				)
		BEGIN
			IF (@OnBoardingStatusID=4) --On-Hold Status
				BEGIN
					INSERT INTO [dbo].OnBoardingStatusTxn (OnBoardingStatusID,OfferAcceptedID,CreatedBy,CompanyID)
					VALUES (@OnBoardingStatusID,@OfferAcceptedID,@CreatedOrModifiedBy,@CompanyID)
					SET @ID = @OfferAcceptedID
				END
			ELSE
				BEGIN
					--update onhold status modified date
					UPDATE [dbo].OnBoardingStatusTxn
							SET ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = DATEADD(day,-1,getdate())
							WHERE CompanyID=@CompanyID
							AND OfferAcceptedID = @OfferAcceptedID 
							AND OnBoardingStatusID=4 --on hold status
							AND ModifiedDate IS NULL

					IF (NOT EXISTS (SELECT 1 FROM OnBoardingStatusTxn WITH (NOLOCK)
								WHERE OfferAcceptedID = @OfferAcceptedID AND CompanyID=@CompanyID
								AND OnBoardingStatusID<>4
						))
						BEGIN
							INSERT INTO [dbo].OnBoardingStatusTxn (
								OnBoardingStatusID
								,OfferAcceptedID
								,CreatedBy
								,CompanyID
								)
							VALUES (
								@OnBoardingStatusID
								,@OfferAcceptedID
								,@CreatedOrModifiedBy
								,@CompanyID
								)

							SET @ID = @OfferAcceptedID
						END
					ELSE
						BEGIN
							UPDATE [dbo].OnBoardingStatusTxn
							SET OnBoardingStatusID = @OnBoardingStatusID
								,ModifiedBy = @CreatedOrModifiedBy
								,ModifiedDate = GETDATE()
							WHERE OfferAcceptedID = @OfferAcceptedID AND  CompanyID=@CompanyID
							AND OnBoardingStatusID<>4
							SET @ID = @OfferAcceptedID
						END
				END
			IF (@OnBoardingStatusID=1)--cleared then send check in email to cadidate 
				BEGIN
					-- Insert Email For Client Hardware request 
					DECLARE @ClientAccountTypeID INT=0,@SelectionID INT=0
					
					SELECT @SelectionID=S.SelectionID ,@ClientAccountTypeID=client.ClientAccountTypeID FROM Selection S WITH(NOLOCK)
						INNER JOIN MultipleSelection MS WITH(NOLOCK)
							ON MS.SelectionID=S.SelectionID
						INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
							ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) 
							ON RM.RequirementID=S.RequirementID
						INNER JOIN ClientMAster  client WITH(NOLOCK) 
							ON client.ClientID=RM.ClientID
						WHERE 
							oTxn.OfferAcceptedID=@OfferAcceptedID
						IF (@ClientAccountTypeID=0 OR @ClientAccountTypeID IS NULL)
							BEGIN
								SET @ClientAccountTypeID=1
							END
						EXEC Beta_usp_Insert_ContactClientITForHardware_Notification_ToUser
                          @SelectionID,
                          @CreatedOrModifiedBy,                         
                          @ClientAccountTypeID,
                          @CompanyID;
					----EXEC Beta_Usp_ConsultantStatrs_Notification_ToCandidate @OfferAcceptedID

						--EXEC Beta_usp_Insert_ContractDocumentClearance_Notification_ToUser
						--	@SelectionID,
						--	@CreatedOrModifiedBy,							  
						--	@CompanyID;

						EXEC Beta_usp_Insert_ContractDocumentClearance_Notification_ToUser
							@SelectionID,
							@CreatedOrModifiedBy,                           
							@CompanyID;
				END
			IF (@OnBoardingStatusID=5)
				BEGIN
				DEClare @CandidateName varchar(250)='',@ClientName varchar(200)='',@EID INT=0
				DECLARE @EmailBody varchar(MAX)='',@EmailSubject varchar(1000)='',@EmailTo varchar(200)

				SELECT @EmailTo=KeyValue FROM AppConfig WITH(NOLOCK) where KeyText='AuditReview.EmailTo'
				
				SELECT @CandidateName=ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email),
				@ClientName=CM.ClientName
				FROM OfferAcceptedMaster OAM WITH(NOLOCK)	
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)							ON S.SelectionID=MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)				ON RM.RequirementID=S.RequirementID							
			INNER JOIN ClientMaster CM WITH(NOLOCK)						ON CM.ClientID=RM.ClientID		
			INNER JOIN CandidateMaster CC WITH(NOLOCK)					ON CC.CandidateID=S.CandidateID
			WHERE OAM.OfferAcceptedID=@OfferAcceptedID AND OAM.CompanyID=@CompanyID
				
					SELECT @EmailBody=ViewContent
										FROM ViewMaster WITH(NOLOCK) 
										WHERE ViewPath='/Views/MailTemplate/AuditReview.cshtml'
							IF(@EmailBody IS NOT NULL)
							BEGIN
								SET @EmailSubject =  'Audit Review for '+@CandidateName +'for client '+@ClientName
								 EXEC Beta_usp_IU_EmailNotificationToUser
															  @EmailTo,
															  NULL,
															  NULL,
															  @EmailSubject,
															  @EmailBody,
															  1,
															  55,
															  @CompanyID,
															  @EID OUTPUT;
							END


				END

		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

