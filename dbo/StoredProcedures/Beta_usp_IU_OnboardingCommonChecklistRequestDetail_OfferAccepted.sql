CREATE PROCEDURE [Beta_usp_IU_OnboardingCommonChecklistRequestDetail_OfferAccepted]
@RequestDetailID INT=0
,@OnboardingCheckListMasterID INT=0
,@KeyID INT
,@Value NVARCHAR(MAX)
,@Comments VARCHAR(1000)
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
                 FROM OnboardingCommonChecklistRequestDetail OCRD WITH(NOLOCK)
                 WHERE OCRD.OnboardingCheckListMasterID = @OnboardingCheckListMasterID
                       AND OCRD.KeyID = @KeyID
                       AND OCRD.OfferAcceptedID = @OfferAcceptedID 
					   AND OCRD.CompanyID=@CompanyID
             )
                 BEGIN
                     INSERT INTO OnboardingCommonChecklistRequestDetail
                     (OnboardingCheckListMasterID
						,KeyID
						,Value
						,Comments
						,CreatedBy
						,CreatedOn						
						,OfferAcceptedID
						,CompanyID						
                     )
                     VALUES
                     (@OnboardingCheckListMasterID,
                      @KeyID,
                      @Value,
					  @Comments,
                      @CreatedOrModifiedBy,
                      GETDATE(),
                      @OfferAcceptedID
					  ,@CompanyID
                     );
                     SET @ID = @@IDENTITY;
                 END;
             ELSE
                 BEGIN
                     UPDATE [OnboardingCommonChecklistRequestDetail]
                       SET
                           [Value] = @Value,
						   Comments=@Comments,
                           UpdatedBy = @CreatedOrModifiedBy,
                           UpdatedOn = GETDATE()
                     WHERE OnboardingCheckListMasterID = @OnboardingCheckListMasterID
                           AND KeyID = @KeyID
                           AND OfferAcceptedID = @OfferAcceptedID;
                     
					 SELECT @ID = OnboardingCommonChecklistRequestDetailID
                     FROM OnboardingCommonChecklistRequestDetail OCRD WITH(NOLOCK)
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

