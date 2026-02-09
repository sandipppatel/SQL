CREATE PROCEDURE [Beta_usp_IU_OnboardingChecklistRequestDetail_OfferAccepted]
@RequestDetailID INT=0
,@OnboardingCheckListMasterID INT=0
,@KeyID INT
,@Value NVARCHAR(MAX)
,@CreatedOrModifiedBy INT=0
,@OfferAcceptedID INT=0
,@CompanyID TINYINT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 DECLARE @ID INT=0
             IF NOT EXISTS
             (
                 SELECT 1
                 FROM OnboardingChecklistRequestDetail OCRD WITH(NOLOCK)
                 WHERE OCRD.OnboardingCheckListMasterID = @OnboardingCheckListMasterID
                       AND OCRD.KeyID = @KeyID
                       AND OCRD.OfferAcceptedID = @OfferAcceptedID 
					   AND OCRD.CompanyID=@CompanyID
             )
                 BEGIN
                     INSERT INTO OnboardingChecklistRequestDetail
                     (OnboardingCheckListMasterID
						,KeyID
						,Value
						,CreatedBy
						,CreatedOn						
						,OfferAcceptedID
						,CompanyID						
                     )
                     VALUES
                     (@OnboardingCheckListMasterID,
                      @KeyID,
                      @Value,
                      @CreatedOrModifiedBy,
                      GETDATE(),
                      @OfferAcceptedID
					  ,@CompanyID
                     );
                     SET @ID = @@IDENTITY;
                 END;
             ELSE
                 BEGIN
                     UPDATE [OnboardingChecklistRequestDetail]
                       SET
                           [Value] = @Value,
                           UpdatedBy = @CreatedOrModifiedBy,
                           UpdatedOn = GETDATE()
                     WHERE OnboardingCheckListMasterID = @OnboardingCheckListMasterID
                           AND KeyID = @KeyID
                           AND OfferAcceptedID = @OfferAcceptedID;
                     
					 SELECT @ID = OnboardingChecklistRequestDetailID
                     FROM OnboardingChecklistRequestDetail OCRD WITH(NOLOCK)
                     WHERE OCRD.OnboardingCheckListMasterID = @ID
                           AND OCRD.KeyID = @KeyID
                           AND OCRD.OfferAcceptedID = @OfferAcceptedID;						   
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

