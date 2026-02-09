CREATE PROCEDURE [dbo].[Usp_AI_GetAll_DEJobsByCandidatelocation]
-- =============================================   
-- Author      : Sunil Jadhav 
-- Create date : 24-12-2025   
-- Description : GET Zipcode-wise Open and Active jobs list from DE jobs .   
-- Parameters desc:  
--==============================================   
/*Change History  
---------------------------------------------------------  
SrNo	Updated Date		UpdatedBy			DESC  
*/
----DECLARE
@CandidateID INT = 0,
@Miles       INT = 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
  DECLARE @ZipCode NVARCHAR(15) = ''
         ,@ZipCodeID INT =0
  DECLARE @StartLatitude FLOAT, 
          @StartLongitude FLOAT

IF @MILES IS NULL or @MILES ='' OR @MILES=0
		BEGIN
		SET @MILES=50
		END 


	SELECT @ZipCodeID=ZipCodeID,
		   @ZipCode=ZipCode,
		   @StartLatitude=Latitude,
		   @StartLongitude=Longitude
	FROM Beta_vw_Candidate_Address
		 WHERE CandidateID =@CandidateID;

DECLARE @Geo GEOGRAPHY,
					@LatDelta FLOAT,
					@LonDelta FLOAT;
SET @Geo = GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326);
  
  SELECT DISTINCT JC_Zipcode.JobCollectionID                   
            FROM vw_JobCollectionWithLocationValueIndexed JC_Zipcode WITH (NOLOCK)
            WHERE 
			JC_Zipcode.ZipCode IN ( SELECT DISTINCT AD.ZipCode
				FROM ZIPCodeMaster AD WITH (NOLOCK)
				INNER JOIN CityMaster Cm WITH (NOLOCK) On AD.CityID=Cm.CityID
				INNER JOIN StateMaster SM WITH (NOLOCK) On CM.StateID=SM.StateID
				WHERE ROUND((@Geo.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),
	                  ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @MILES
					AND SM.CountryID=1)
				 AND EXISTS (Select 1 FROM AIDataLake.DBO.RequirementsMetaData RM WITH (NOLOCK)
				                  WHERE SourceID=3
								  AND RM.RequirementID=JC_Zipcode.JobCollectionID);


        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END

GO

