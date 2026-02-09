CREATE PROCEDURE [Beta_Usp_Get_JobAlertMasterByNamenEmail]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:7-May-2020
-- Description	:get  JobAlertMaster  name by email/check if same alert name is exists;
-- Parameters	: Exec [Beta_Usp_Get_JobAlertMasterByNamenEmail] 1
-- =============================================
@AlertName varchar(250) = NULL,
@Email Varchar(250) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
       	 IF ((@AlertName IS NOT NULL AND @AlertName <> '') AND (@Email IS NOT NULL AND @Email <> ''))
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
                                                                               SELECT ','+ZCM.ZIPCode+ISNULL('('+cities.CityName+',', '')+ISNULL(csm.StateShortName+',', '')+ISNULL(ZCM.ZIPCode+')', '')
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
                                                                                                 SELECT ','+cities.CityName+ISNULL('('+csm.StateShortName+')', '')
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
                                                                                                                   SELECT ','+csm.StateName
                                                                                                                   FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                                                        INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = crec.StateID
                                                                                                                   WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                                                                                                                         AND crec.CityID IS NULL
                                                                                                                   FOR XML PATH('')
                                                                                                               ), 1, 1, '')
                                                                                               ), ''))                        --StateIDs = STUFF(
                                                                             
                     FROM JobAlertMaster JA WITH (NOLOCK)
                     WHERE JA.Email = @Email
				 AND JA.AlertName = @AlertName;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

