

CREATE PROCEDURE [Beta_Usp_RTN_IU_JobAlertMaster]
-- =============================================
-- Author: Sandip Patel
-- Create date	: 28-May-2020
-- Description	: For APP Team -> Insert or update JobAlertMaster 

/*Parameters	: Exec [Beta_Usp_IU_JobAlertMaster] 
*/

-- =============================================
@JobAlertMasterID             INT          = 0,
@AlertName                    VARCHAR(999) = NULL,
@Email                        VARCHAR(255) = NULL,
@Keywords                     VARCHAR(999) = NULL,
@Frequency                    VARCHAR(49)  = NULL,
@CityIDs                      VARCHAR(MAX) = NULL,
@StateIDs                     VARCHAR(MAX) = NULL,
@ZipcodeIDs                   VARCHAR(MAX) = NULL,
@IsAlertActive                BIT          = 0,
@IsCandidateWithoutLogin      BIT          = 0,
@CompanyID                    INT          = 0,
@AutoGenratedSourceProsUserId INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @JobAlertID INT, @IsSave bit = null;
             IF(@AlertName <> ''
                AND @AlertName IS NOT NULL
                AND @Email <> ''
                AND @Email IS NOT NULL)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM JobAlertMaster WITH (NOLOCK)
                           WHERE JobAlertMasterID = @JobAlertMasterID
                       ))
                         BEGIN
                             INSERT INTO [dbo].JobAlertMaster
                             (AlertName,
                              Email,
                              Keywords,
                              Frequency,
                              CreatedDate,
                              IsAlertActive,
						IsCandidateWithoutLogin,
						SetAlternateDate
                             )
                             VALUES
                             (@AlertName,
                              @Email,
                              @Keywords,
                              @Frequency,
                              GETDATE(),
                              @IsAlertActive,
						@IsCandidateWithoutLogin,
						DATEADD(d,2,GETDATE())
                             );
                             SET @JobAlertID = IDENT_CURRENT('JobAlertMaster');

					    SET @IsSave = 1;

                             IF(@JobAlertID <> 0
                                AND @JobAlertID IS NOT NULL
                                AND @IsCandidateWithoutLogin <> 0
                                AND @IsCandidateWithoutLogin = 1)
                                 BEGIN
                                     EXEC [Beta_Usp_Email_JobAlertVerification]
                                          @JobAlertID,
                                          @Email,
                                          @CompanyID,
                                          @AutoGenratedSourceProsUserId;
                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].JobAlertMaster
                               SET
                                   AlertName = @AlertName,
                                   Email = @Email,
                                   Keywords = @Keywords,
                                   Frequency = @Frequency,
                                   ModifiedDate = GETDATE(),
                                   IsAlertActive = @IsAlertActive,
							IsCandidateWithoutLogin=@IsCandidateWithoutLogin
                             WHERE JobAlertMasterID = @JobAlertMasterID;
                             SET @JobAlertID = @JobAlertMasterID;
					    SET @IsSave = 0;

                         END;
                 END;

             --add/update JobAlertLocationTxn
             IF @JobAlertID <> 0
                AND ((@CityIDs IS NOT NULL
                      OR @CityIDs <> '')
                     OR (@StateIDs IS NOT NULL
                         OR @StateIDs <> '')
                     OR (@ZipcodeIDs IS NOT NULL
                         OR @ZipcodeIDs <> ''))
                 BEGIN
                     EXEC [dbo].[Beta_Usp_IU_JobAlertLocationTxn]
                          @JobAlertID,
                          @StateIDs,
                          @CityIDs,
                          @ZipcodeIDs;
                 END;
			  IF @IsSave = 1 
				BEGIN
				    SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 231)
				END
			   ELSE IF @IsSave = 0 
				BEGIN
				    SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 232)
				END
             --SELECT @JobAlertID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
		   SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 215)
         END CATCH;
     END;

GO

