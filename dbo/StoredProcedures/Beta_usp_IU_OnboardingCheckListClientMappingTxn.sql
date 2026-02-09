CREATE PROCEDURE [Beta_usp_IU_OnboardingCheckListClientMappingTxn]

-- =============================================
-- Author:		Haresh Kyada
-- Create date:	06/22/2021
-- Description:	To insert or update mapping of checklist to client, department and location
-- =============================================
-- Add the parameters for the stored procedure here
@OnboardingCheckListClientMappingTxnID INT= 0
,@ClientID  INT= 0
,@DepartmentID INT=0
,@ZipCodeID INT= 0
,@OnboardingCheckListMasterID INT= 0
,@CreatedByOrModifiedBy INT= 0
,@CompanyID TINYINT=0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
			IF(@ZipCodeID>0 AND @DepartmentID>0 AND @OnboardingCheckListMasterID>0 AND @ClientID>0)
				BEGIN
             IF NOT EXISTS(SELECT 1 FROM OnboardingCheckListClientMappingTxn WITH(NOLOCK) 
				WHERE DepartmentID=@DepartmentID AND ZipCodeID=@ZipCodeID AND OnboardingCheckListMasterID=@OnboardingCheckListMasterID
				AND ClientID=@ClientID)
					BEGIN
						INSERT INTO OnboardingCheckListClientMappingTxn
                             (ClientID,
                              DepartmentID,
                              ZipCodeID,
                              OnboardingCheckListMasterID,
                              CreatedBy,
                              CreatedDate,
                              ModifiedBy,
                              ModifiedDate,
							  CompanyID
                             )
                             VALUES
                             (@ClientID,
                              @DepartmentID,
                              @ZipCodeID,
                              @OnboardingCheckListMasterID,
                              @CreatedByOrModifiedBy,
                              GETDATE(),
                              NULL,
                              NULL,
							  @CompanyID
                             );  
							SET @OnboardingCheckListClientMappingTxnID = IDENT_CURRENT('OnboardingCheckListClientMappingTxn')                           
					END                    
				END
			SELECT @OnboardingCheckListClientMappingTxnID
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 0;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

