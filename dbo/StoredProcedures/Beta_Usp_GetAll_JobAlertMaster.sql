CREATE PROCEDURE [Beta_Usp_GetAll_JobAlertMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:28-April-2020
-- Description	: get all record of Job Alert Master 
-- Parameters	: Exec [Beta_Usp_GetAll_JobAlertMaster] 'SHAILESHDESAI@rangam.com'
-- =============================================
@Email VARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @Email IS NOT NULL
                OR @Email <> ''
                 BEGIN
                     SELECT JA.JobAlertMasterID,
                            JA.AlertName,
                            JA.Email,
                            JA.Keywords,
                            JA.Frequency,
                            JA.IsAlertActive,
                            JA.CreatedDate,
                            RealTimeJobCount =
                     (
                         SELECT COUNT(DISTINCT JAT.RequirementID)
                         FROM JobAlertTxn JAT WITH (NOLOCK)
                              LEFT JOIN RequirementStatusTxn RSTXN WITH (NOLOCK) ON RSTXN.RequirementID = JAT.RequirementID
                         WHERE JAT.JobAlertMasterID = JA.JobAlertMasterID
                               AND RSTXN.StatusID IN(1, 6, 10, 11)
                     ),
                            RelocationCityorState = (ISNULL(
                                                           (
                                                               SELECT STUFF(
                                                                           (
                                                                               --SELECT ','+ZCM.ZIPCode+ISNULL(' ('+cities.CityName+',', '')+ISNULL(csm.StateShortName+',', '')+ISNULL(ZCM.ZIPCode+')', '')
																			   SELECT ';'+ZCM.ZIPCode+ISNULL(' ('+cities.CityName+',', '')+ISNULL(csm.StateShortName+')', ')')
                                                                               FROM JobAlertLocationTxn crec WITH (NOLOCK)
                                                                                    INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCode =crec.ZIPCode
                                                                                    INNER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = ZCM.CityID
                                                                                    INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
																					INNER JOIN CountryMaster cm WITH (NOLOCK) ON CM.CountryID = csm.CountryID
                                                                               WHERE crec.JobAlertMasterID = JA.JobAlertMasterID AND cm.CountryID = crec.CountryID
                                                                               FOR XML PATH('')
                                                                           ), 1, 1, '')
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
                            COUNT(1) OVER() AS TotalJobCount
                     FROM JobAlertMaster JA WITH (NOLOCK)
                     WHERE LOWER(JA.Email) = LOWER(@Email);
                     --AND JA.IsAlertActive = 1;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

