CREATE PROCEDURE [Beta_usp_IU_OnBoradingChecklistRequestDetailFile_OfferAccepted]
@RequestDetailID INT=0
,@OnboardingCheckListMasterID INT=0
,@KeyID INT
,@Value NVARCHAR(MAX)
,@CreatedOrModifiedBy INT=0
,@File NVARCHAR(max)=NULL
,@OfferAcceptedID INT=0
,@CompanyID TINYINT=0
AS
     BEGIN
         BEGIN TRY
            SET NOCOUNT ON;
			DECLARE @ID INT=0
            SELECT @ID=OnboardingChecklistRequestDetailID FROM OnboardingChecklistRequestDetail WITH(NOLOCK)
				WHERE OnboardingCheckListMasterID=@OnboardingCheckListMasterID
				AND KeyID=@KeyID AND CompanyID=@CompanyID AND OfferAcceptedID=@OfferAcceptedID
			IF(@ID=0)
				BEGIN
					INSERT INTO OnboardingChecklistRequestDetail(
						OnboardingCheckListMasterID
						,KeyID
						,Value
						,CreatedBy
						,CreatedOn
						,OfferAcceptedID
						,CompanyID)
					VALUES(@OnboardingCheckListMasterID,@KeyID,@keyID,@CreatedOrModifiedBy,GETDATE(),@OfferAcceptedID,@CompanyID)
					
					SET @ID = IDENT_CURRENT('OnboardingChecklistRequestDetail')					
				END
            IF(@File IS NOT NULL AND @ID>0)
                 BEGIN
                     IF NOT EXISTS(SELECT 1 FROM OnBoradingChecklistRequestDetailFile ORF WITH(NOLOCK)
                         WHERE ORF.OnboardingChecklistRequestDetailID = @ID 
                     )
                         BEGIN
                             INSERT INTO OnBoradingChecklistRequestDetailFile
                             (OnboardingChecklistRequestDetailID
								,[File]
								,[FileName]
								,UploadDate
								,UploadedBy
								,CompanyID
                             )
                             VALUES
                             (@ID,
                              CAST(@File AS VARBINARY(MAX)),
                              @Value,
                              GETDATE(),
							  @CreatedOrModifiedBy,                              
							  @CompanyID
                             );
                         END;
                     ELSE
                         BEGIN
                             UPDATE [OnBoradingChecklistRequestDetailFile]
                               SET
                                   [File] = CAST(@File AS VARBINARY(MAX)),
                                   FileName = @Value,
                                   UploadedBy = @CreatedOrModifiedBy,
                                   UploadDate = GETDATE()
                             WHERE OnboardingChecklistRequestDetailID = @ID AND CompanyID=@CompanyID;
                         END;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

