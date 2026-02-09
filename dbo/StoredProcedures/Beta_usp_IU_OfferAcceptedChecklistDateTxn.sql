CREATE PROCEDURE [Beta_usp_IU_OfferAcceptedChecklistDateTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 25/06/2021
-- Description:	To insert start date and end date for checklist at offer accepted page
-- =============================================
-- Add the parameters for the stored procedure here
@CompanyID TINYINT=0
,@OnboardChecklist Beta_OfferAcceptedChecklistDateTxn READONLY
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
            
			
			 INSERT INTO OfferAcceptedChecklistDateTxn(
				OfferAcceptedID
				,OnboardingCheckListMasterID
				,StartDate
				,EndDate
				,CreatedBy
				,CreatedDate
				,CompanyID)
			SELECT OC.OfferAcceptedID
				,OC.OnboardingCheckListMasterID
				,CASE WHEN OC.StartDate IS NULL THEN NULL ELSE OC.StartDate END
				,CASE WHEN OC.EndDate IS NULL  THEN NULL ELSE OC.EndDate END
				,OC.CreatedBy
				,GETDATE()
				,@CompanyID
			FROM @OnboardChecklist OC
			LEFT JOIN OfferAcceptedChecklistDateTxn OT WITH(NOLOCK)
				ON OT.OfferAcceptedID=OC.OfferAcceptedID
					AND OC.OnboardingCheckListMasterID=ot.OnboardingCheckListMasterID
			WHERE OT.OnboardingCheckListMasterID IS NULL
			 
			UPDATE OfferAcceptedChecklistDateTxn
				SET StartDate=CASE WHEN OC.StartDate IS NULL THEN NULL ELSE OC.StartDate END
					,Enddate=CASE WHEN OC.EndDate IS NULL OR OC.EndDate='' THEN NULL ELSE OC.EndDate END
					,ModifiedBy = OC.CreatedBy,
					ModifiedDate = GETDATE()
            FROM OfferAcceptedChecklistDateTxn  OT
			INNER JOIN @OnboardChecklist OC
				ON OC.OfferAcceptedID=OT.OfferAcceptedID
				AND OT.OnboardingCheckListMasterID=OC.OnboardingCheckListMasterID                 
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

