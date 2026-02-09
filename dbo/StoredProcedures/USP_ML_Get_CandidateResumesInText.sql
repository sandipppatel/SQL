
CREATE PROCEDURE [USP_ML_Get_CandidateResumesInText] 

/*
Author		 : Sandip Patel.
Updated On	 : 16/09/2019
Description	 : Fecth records for Candidate Resume
Parameters	 : EXEC [USP_ML_Get_CandidateResumesInText]  '75052',50 
DECLARE 
*/

--DECLARE
@Zipcode NVARCHAR(20) = '',
@Miles   INT          = 50
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @StartLatitude FLOAT, @StartLongitude FLOAT;
             DECLARE @GEO1 GEOGRAPHY;
             SET @Miles = 40;
             SELECT @StartLatitude = Latitude,
                    @StartLongitude = Longitude
             FROM Zipcodemaster WITH (NOLOCK)
             WHERE ZipCode = @ZipCode;
             SET @geo1 = GEOGRAPHY ::Point(@StartLatitude, @StartLongitude, 4326);
             SELECT TOP 200000 cm.CandidateID,
                              CR.ResumeContent AS ResumeText,
						LastUpdate =(datediff(month,cm.ProfileUpdatedOn,getdate()))
             FROM [dbo].CandidateMaster CM WITH (NOLOCK)
                  INNER JOIN [dbo].[CandidateContactTxn] CCR WITH (NOLOCK) ON CM.CandidateID = CCR.CandidateID
                  INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCR.AddressID
                  INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
                  LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
             WHERE cm.CompanyID = 1
                   --AND (CAST(cm.ModifiedDate AS DATE) > DATEADD(month, -72, GETDATE())
                   --     OR CAST(cm.CreatedDate AS DATE) > DATEADD(month, -72, GETDATE()))
                   AND ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) <= @MILES
             AND NOT EXISTS
             (
                 SELECT 1
                 FROM CandidateFlag CF WITH (NOLOCK)
                 WHERE CF.FlagID IN(8, 11, 14)
                 AND CF.CandidateID = CM.CandidateID
             )
             --AND NOT EXISTS
             --(
             --    SELECT 1
             --    FROM Beta_vw_HiredCandidateList hc WITH (NOLOCK)
             --    WHERE hc.CandidateID = CM.CandidateID
             --)
             ORDER BY ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) ASC,
                      cm.CreatedDate,
                      cm.ModifiedDate DESC;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

