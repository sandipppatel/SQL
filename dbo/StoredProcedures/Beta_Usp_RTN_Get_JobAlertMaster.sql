

CREATE PROCEDURE [Beta_Usp_RTN_Get_JobAlertMaster]
-- =============================================
-- Author: Sandip Patel
-- Create date	:28-May-2020
-- Description	:For APP Team -> GET JobAlertMaster  by  Id.
-- Parameters	: Exec [Beta_Usp_Get_JobAlertMaster] 11 
--;;z-48085;z-48001 z-48085;z-48001; c-3196s-33z-56222;z-89024; c-3196;s-33;z-56222;z-89024;;;z-48085;z-48001;
-- =============================================
@JobAlertMasterID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @JobAlertMasterID <> 0
                AND @JobAlertMasterID > 0
                 BEGIN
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
                                              LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCode = crec.ZIPCode
                                              LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = ZCM.CityID
                                              LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                                         WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                                         FOR XML PATH('')
                                     ), 1, 1, '')
                     ),
                            CityNames =
                     (
                         SELECT STUFF(
                                     (
                                         SELECT ','+cities.CityName+ISNULL('('+csm.StateShortName+')', '')
                                         FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                              LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = crec.CityID
                                              LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                                         WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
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
                                         WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                                               AND crec.CityID IS NULL
                                         FOR XML PATH('')
                                     ), 1, 1, '')
                     ),
                            RelocationCityorState = (ISNULL(
                                                           (
                                                               SELECT STUFF(
                                                                           (
                                                                               SELECT ','+ZCM.ZIPCode+ISNULL(' ('+cities.CityName+',', '')+ISNULL(csm.StateShortName+',', '')+ISNULL(ZCM.ZIPCode+')', '')
                                                                               FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                    LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCode = crec.ZIPCode
                                                                                    LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = ZCM.CityID
                                                                                    LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                                                                               WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                                                                               FOR XML PATH('')
                                                                           ), 1, 1, '')
                                                           )+'; ', '')+ISNULL(
                                                                             (
                                                                                 SELECT STUFF(
                                                                                             (
                                                                                                 SELECT ','+cities.CityName+ISNULL(' ('+cities.CityName+','+csm.StateShortName+')', '')
                                                                                                 FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                                      LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = crec.CityID
                                                                                                      LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                                                                                                 WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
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
                                                                                                                         AND crec.CityID IS NULL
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
                                                                                                               SELECT ';z-'+RTRIM(LTRIM(STR(Zipcode)))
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

