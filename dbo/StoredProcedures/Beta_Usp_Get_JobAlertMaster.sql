CREATE PROCEDURE [Beta_Usp_Get_JobAlertMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:27-April-2020
-- Description	:get  JobAlertMaster  by  Id;
-- Parameters	: Exec [Beta_Usp_Get_JobAlertMaster] 119
--;;z-48085;z-48001 z-48085;z-48001; c-3196s-33z-56222;z-89024; c-3196;s-33;z-56222;z-89024;;;z-48085;z-48001;
-- =============================================
----------------------------------------------------------------------------------------------------
--Update History :-
----------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1.						   09 Jan 2023					  Kruti tur						Removed STR from Zipcode select stuff | Error : converting data type nvarchar to float.	
-- =============================================
@JobAlertMasterID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @JobAlertMasterID <> 0
                AND @JobAlertMasterID > 0
                 BEGIN
--				 DECLARE @CountryId int SET @countryid = (
--					SELECT top 1 csm.countryid
--                                         FROM JobAlertLocationTxn crec WITH (NOLOCK)
--										      INNER JOIN JobAlertMaster JA WITH(NOLOCK) ON crec.JobAlertMasterID = JA.JobAlertMasterID
--                                              INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = crec.StateID
--)
                     SELECT JA.JobAlertMasterID,
                            JA.AlertName,
                            JA.Email,
                            JA.Keywords,
                            JA.Frequency,
                            JA.IsAlertActive,
                            JA.CreatedDate,
                            ZipCodesNames =
                     (
                         SELECT STUFF(
                                     (
                                         SELECT ','+ZCM.ZIPCode+ISNULL('('+cities.CityName+',', '')+ISNULL(csm.StateShortName+',', '')+ISNULL(ZCM.ZIPCode+')', '')
                                         FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                              INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCode = crec.ZIPCode
                                              INNER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = ZCM.CityID
                                              INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
											  INNER JOIN CountryMaster cm WITH (NOLOCK) ON CM.CountryID = csm.CountryID
                                         WHERE crec.JobAlertMasterID = JA.JobAlertMasterID and cm.CountryID = crec.CountryID
                                         FOR XML PATH('')
                                     ), 1, 1, '')
                     ),
                            CityName =
                     (
                         SELECT STUFF(
                                     (
                                         SELECT ','+cities.CityName+ISNULL('('+csm.StateShortName+')', '')
                                         FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                              INNER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = crec.CityID
                                              INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                                         WHERE crec.JobAlertMasterID = JA.JobAlertMasterID AND csm.CountryID = crec.CountryID
                                         FOR XML PATH('')
                                     ), 1, 1, '')
                     ),
                            StateNames =
                     (
                         SELECT STUFF(
                                     (
                                         SELECT ','+csm.StateName
                                         FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                              INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = crec.StateID
                                         WHERE crec.JobAlertMasterID = JA.JobAlertMasterID AND csm.CountryID = crec.CountryID
                                               AND crec.CityID IS NULL
                                         FOR XML PATH('')
                                     ), 1, 1, '')
                     ),
					 CountryID = 
                     (
                         SELECT CountryId from CountryMaster WITH(NOLOCK) 
							WHERE CountryID IN(SELECT TOP 1 CountryID FROM JobAlertLocationTxn WITH(NOLOCK) WHERE JobAlertMasterID = @JobAlertMasterID) -- added by kruti
                     ),
                     RelocationCityorState = (ISNULL(
                                                           (
                                                               SELECT STUFF(
                                                                           (
                                                                             --SELECT ','+ZCM.ZIPCode+ISNULL(' ('+cities.CityName+',', '')+ISNULL(csm.StateShortName+',', '')+ISNULL(ZCM.ZIPCode+')', '')
																			   SELECT ';'+ZCM.ZIPCode+ISNULL(' ('+cities.CityName+',', '')+ISNULL(csm.StateShortName+')', ')')
                                                                               FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                    INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCode = crec.ZIPCode
                                                                                    INNER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = ZCM.CityID
                                                                                    INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
																					inner join CountryMaster cm  WITH (NOLOCK) ON cm.CountryID = csm.CountryID
                                                                               WHERE crec.JobAlertMasterID = JA.JobAlertMasterID  and cm.CountryID = crec.CountryID FOR XML PATH('')), 1, 1, '')
                                                           )+'; ', '')+ISNULL(
                                                                             (
                                                                                 SELECT STUFF(
                                                                                             (
                                                                                                 SELECT ','+cities.CityName+ISNULL(' ('+cities.CityName+','+csm.StateShortName+')', '')
                                                                                                 FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                                      INNER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = crec.CityID
                                                                                                      INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                                                                                                 WHERE crec.JobAlertMasterID = JA.JobAlertMasterID AND csm.CountryID = crec.CountryID
                                                                                                 FOR XML PATH('')
                                                                                             ), 1, 1, '')
       )+'; ', '')+ISNULL(
                                                                                               (
                                                                                                   SELECT STUFF(
                                                                                                               (
                                                                                                                   SELECT ','+csm.StateName+ISNULL(' ('+csm.StateShortName+')', '')
                                                                                                                   FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                                                        INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = crec.StateID
                                                                                                                   WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                                                                                                                         AND crec.CityID IS NULL AND csm.CountryID = crec.CountryID
                                                                                                                   FOR XML PATH('')
                                                                                                               ), 1, 1, '')
                                                                                               )+'; ', '')),
                            SelectedCityorState =
                     (
                         SELECT REPLACE(CONCAT(ISNULL(
                                                     (
                                                         SELECT STUFF(
                                                                     (
                                                                         SELECT ';c-'+RTRIM(LTRIM(STR(CityID)))
                                                                         FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                         WHERE JobAlertMasterID = JA.JobAlertMasterID
                                                                               AND CityID IS NOT NULL
                                                                         FOR XML PATH('')
                                                                     ), 1, 1, '')
                                                     ), ''), ';', ISNULL(
                                                                        (
                                                                            SELECT STUFF(
                                                                                        (
                                                                                            SELECT ';s-'+RTRIM(LTRIM(STR(StateID)))
                                                                                            FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                            WHERE JobAlertMasterID = JA.JobAlertMasterID
                                                                                                  AND StateID IS NOT NULL
                                                                                            FOR XML PATH('')
                                                                                        ), 1, 1, '')
                                                                        ), ''), ';', ISNULL(
                                                                                           (
                                                                                               SELECT STUFF(
                                        (
                                                                                                               SELECT ';z-'+RTRIM(LTRIM((Zipcode)))
                                                                                                               FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                                               WHERE JobAlertMasterID = JA.JobAlertMasterID
                                                                                                                     AND Zipcode IS NOT NULL
                                                                                                               FOR XML PATH('')
                                                                                                           ), 1, 1, '')
                                                                                           ), ''), ';'), ';;', ';')
                     )
                     FROM JobAlertMaster JA WITH (NOLOCK)
                     WHERE JA.JobAlertMasterID = @JobAlertMasterID;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

