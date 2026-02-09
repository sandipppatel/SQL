CREATE PROCEDURE [Beta_Usp_IU_JobAlertLocationTxn] 
-- =============================================
-- Author :Apeksha Patel
-- Create date	: 27-April-2020
--Description :	Insert/update JobAlertLocationTxn
-- EXEC [Beta_Usp_IU_JobAlertLocationTxn] 34,NULL,NULL,'60085,02355,'
 
--Update History :-
----------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1.                           20-Jul-2023					  Kruti tur                     Added @CountryID - 9594
--2                           08 Jan 2024                    Sunil Jadhav                  Zipcode Issue --replaced Split fuction to String_Split
----------------------------------------------------------------------------------------------------
-- =============================================
@JobAlertID INT          = 0,
@StateIDs   VARCHAR(MAX) = NULL,
@CityIDs    VARCHAR(MAX) = NULL,
@ZipcodeIDs NVARCHAR(MAX) = NULL,
@CountryID  INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DELETE FROM JobAlertLocationTxn
             WHERE JobAlertMasterID = @JobAlertID;
             IF(@ZipcodeIDs IS NOT NULL
                OR @ZipcodeIDs != '')
                 BEGIN
                     DECLARE @tblJobAlertzipcode TABLE
                     (rowId     INT Identity (1,1),
                      zipcodeID NVARCHAR(30)
                     );
                     INSERT INTO @tblJobAlertzipcode
                            SELECT 
                                   Value
                            FROM String_Split(@ZipcodeIDs, ',');
					
                     --DELETE FROM JobAlertLocationTxn
                     --WHERE JobAlertMasterID = @JobAlertID
                     --      AND ZIPCodeID NOT IN
                     --(
                     --    SELECT zipcodeID
                     --    FROM @tblJobAlertzipcode
                     --);
                     INSERT INTO JobAlertLocationTxn
                     (JobAlertMasterID,
                      ZIPCode,
                      CityID,
                      StateID,
					  CountryID
                     )
                            SELECT @JobAlertID,
                                   --(
                                   --    SELECT ZIPCodeID
                                   --    FROM ZIPCodeMaster zm WITH (nolock)
                                   --    WHERE zm.ZIPCode = CAST(zipcodeID AS NVARCHAR)
                                   --),
                                   zipcodeID,
                                   NULL,
                                   --(
                                   --    SELECT CityID
                                   --    FROM ZIPCodeMaster zm WITH (nolock)
                                   --    WHERE zm.ZIPCodeID = zipcodeID
                                   --),
                                   NULL,
								   @CountryID
                            FROM @tblJobAlertzipcode;
                     --WHERE zipcodeID NOT IN
                     --(
                     --    SELECT ZIPCodeID
                     --    FROM JobAlertLocationTxn
                     --    WHERE JobAlertMasterID = @JobAlertID
                     --);
                 END; 
             IF(@CityIDs IS NOT NULL
                OR @CityIDs != '')
                 BEGIN
                     DECLARE @tblJobAlertCity TABLE
                     (rowId      INT,
                      JobAlertID INT,
                      ZIPCode    NVARCHAR(30),
                      CityId     INT,
                      StateID    INT
                     );
                     INSERT INTO @tblJobAlertCity
                            SELECT DelimitedSplit8K.ItemNumber,
                                   @JobAlertID,
             NULL,
                                   DelimitedSplit8K.Item,
                                   NULL
                            FROM DelimitedSplit8K(@CityIDs, ',')
							WHERE DelimitedSplit8K.Item IS NOT NULL ;

                     --DELETE FROM JobAlertLocationTxn
                     --WHERE JobAlertMasterID = @JobAlertID
                     --      AND CityID NOT IN
                     --(
                     --    SELECT CityId
                     --    FROM @tblJobAlertCity
                     --);
                     INSERT INTO JobAlertLocationTxn
                     (JobAlertMasterID,
                      ZIPCode,
                      CityID,
                      StateID
                     )
                            SELECT @JobAlertID,
                                   NULL,
                                   CityId,
                                   NULL
                            --(
                            --    SELECT StateID
                            --    FROM CityMaster cm WITH (nolock)
                            --    WHERE cm.CityID = CityId
                            --)
                            FROM @tblJobAlertCity;
                     --WHERE CityId NOT IN
                     --(
                     --    SELECT CityID
                     --    FROM JobAlertLocationTxn
                     --    WHERE JobAlertMasterID = @JobAlertID
                     --);
                 END;
             IF(@StateIDs IS NOT NULL
                OR @StateIDs != '')
                 BEGIN
                     DECLARE @tblJobAlertState TABLE
                     (rowId   INT,
                      StateID INT
                     );
                     INSERT INTO @tblJobAlertState
                            SELECT DelimitedSplit8K.ItemNumber,
                                   DelimitedSplit8K.Item
                            FROM DelimitedSplit8K(@StateIDs, ',');
                     --DELETE FROM JobAlertLocationTxn
                     --WHERE JobAlertMasterID = @JobAlertID
                     --      AND StateID NOT IN
                     --(
                     --    SELECT StateID
                     --    FROM @tblJobAlertState
                     --);
                     INSERT INTO JobAlertLocationTxn
                     (JobAlertMasterID,
                      ZIPCode,
                      CityID,
                      StateID
                     )
                            SELECT @JobAlertID,
                                   NULL,
                                   NULL,
                                   StateID
                            FROM @tblJobAlertState;
                     --WHERE StateID NOT IN
                     --(
                     --    SELECT StateID
                     --    FROM JobAlertLocationTxn
                     --    WHERE JobAlertMasterID = @JobAlertID
                     --);

                 END;
             SET NOCOUNT OFF;
             --select * from MediaCategoryMappingTxn
             --SELECT 1 AS SUCCESS
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

