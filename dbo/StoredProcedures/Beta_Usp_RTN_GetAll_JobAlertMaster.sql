
CREATE PROCEDURE [Beta_Usp_RTN_GetAll_JobAlertMaster]
-- =============================================
-- Author: Sandip Patel
-- Create date	:28-MAY-2020
-- Description	:For APP Team -> GET all record of Job Alert Master 
-- Parameters	: Exec [Beta_Usp_RTN_GetAll_JobAlertMaster] 'tk@app.com'
-- Revised - Toseef - 19/05/2023 - Added output RelocationIds Country CAB-9157
-- ============================================= 
-- DECLARE 
@Email VARCHAR(255) = NULL
AS
BEGIN
    BEGIN TRY
             SET NOCOUNT ON;
             IF @Email IS NOT NULL
        OR @Email <> ''
                 BEGIN

        WITH
            SS
            AS
            (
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
                     RelocationIds = (ISNULL(
                                                           (
                                                               SELECT STUFF(
                                                                           (
                                                                               SELECT ';'+ISNULL('z-'+ZCM.ZIPCode, '')
                        FROM JobAlertLocationTxn crec WITH (NOLOCK)
                            LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCode =crec.ZIPCode
                            LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = ZCM.CityID
                            LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                        WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                        FOR XML PATH('')
                                                                           ), 1, 1, '')
                                                           ), '')+ISNULL(
                                                                             (
                                                                                 SELECT STUFF(
                                                                                             (
                                                                                                SELECT ';'+ISNULL('c-'+ CONVERT(varchar(10),cities.CityID), '')
                        FROM JobAlertLocationTxn crec WITH (NOLOCK)
                            LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = crec.CityID
                            LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                        WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                        FOR XML PATH('')
                                                                                             ), 1, 1, '')
                                                                             ), '')+ISNULL(
                                                                                               (
                                                                                                   SELECT STUFF(
                                                                                                               (
                                                                                                   SELECT ';'+ISNULL('s-'+ CONVERT(varchar(10), csm.StateID), '')
  FROM JobAlertLocationTxn crec WITH (NOLOCK)
                            INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = crec.StateID
                        WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                            AND crec.CityID IS NULL
                        FOR XML PATH('')
                                                                                                               ), 1, 1, '')
                                                                                               ), '')),
                    RelocationCityorState = (ISNULL(
                                                           (
                                                               SELECT STUFF(
                                                                           (
                                                                               SELECT ';'+ISNULL(cities.CityName, '')+ISNULL(', '+csm.StateShortName, '')+ISNULL(' '+ZCM.ZIPCode, '')
                        FROM JobAlertLocationTxn crec WITH (NOLOCK)
                            LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCode =crec.ZIPCode
                            LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = ZCM.CityID
                            LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                        WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                        FOR XML PATH('')
                                                                           ), 1, 1, '')
                                                           ), '')+ISNULL(
                                                                             (
                                                                                 SELECT STUFF(
                                                                                             (
                                                                                                 SELECT ';'+ ISNULL(cities.CityName+','+csm.StateShortName, '')
                        FROM JobAlertLocationTxn crec WITH (NOLOCK)
                            LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = crec.CityID
                            LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID
                        WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                        FOR XML PATH('')
                                                                                             ), 1, 1, '')
                                                                             ), '')+ISNULL(
                                                                                               (
                                                                                                   SELECT STUFF(
                                                                                                               (
                                                                                                                   SELECT ';'+csm.StateName + ' ' +ISNULL(csm.StateShortName, '')
                        FROM JobAlertLocationTxn crec WITH (NOLOCK)
                            INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = crec.StateID
                        WHERE crec.JobAlertMasterID = JA.JobAlertMasterID
                            AND crec.CityID IS NULL
                        FOR XML PATH('')
                                                                                                               ), 1, 1, '')
                                                                                               ), '')),
                    COUNT(1) OVER() AS TotalJobCount
                FROM JobAlertMaster JA WITH (NOLOCK)
                WHERE LOWER(JA.Email) = LOWER(@Email)
            )
        Select JobAlertMasterID,
    AlertName,
            Email,
            Keywords,
            Frequency,
            IsAlertActive,
            CreatedDate,
            RealTimeJobCount,
            REPLACE (RelocationIds , ';;',';') AS RelocationIds,
            --STUFF(RelocationCityorState,LEN(RelocationCityorState)-1,1,'')  as 
            REPLACE (RelocationCityorState , ';;',';') AS RelocationCityorState,
            TotalJobCount
        from SS
    --AND JA.IsAlertActive = 1; Schenectady, NY 12301;New York, NY 10001;
    END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
END;

GO

