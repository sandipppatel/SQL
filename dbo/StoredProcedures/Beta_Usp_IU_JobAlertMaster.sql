CREATE PROCEDURE [Beta_Usp_IU_JobAlertMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	: 27-April-2020
-- Description	: Insert or update JobAlertMaster 

/*Parameters	: Exec [Beta_Usp_IU_JobAlertMaster] 155,new user,user@gmail.com,java developer,alternate day,null,null,12345,false,true,1,55,1
*/
--Update History :-
----------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1                           04-(Aug)-2023				      Kruti tur                     Made email,job alert name and keyword unique(line:57)
--2							  15-Dec-2023					  Kruti tur						Cab : 9703 | commented condition from not exist : AND AlertName = @AlertName AND Email = @Email AND Keywords = @Keywords															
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
@AutoGenratedSourceProsUserId INT          = 0,
@CountryID					  INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @JobAlertID INT;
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
						   --AND AlertName = @AlertName AND Email = @Email AND Keywords = @Keywords
                       )
					   )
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
                          @ZipcodeIDs,
						  @CountryID;
                 END;
             SELECT @JobAlertID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

