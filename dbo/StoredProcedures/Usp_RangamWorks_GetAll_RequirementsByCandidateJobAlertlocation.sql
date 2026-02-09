CREATE PROCEDURE [dbo].[Usp_RangamWorks_GetAll_RequirementsByCandidateJobAlertlocation]   
-- =============================================   
-- Author      : Sunil Jadhav 
-- Create date : 24-11-2025   
-- Description : Get Requirements by CandidateJobAlert Location    
-- Parameters desc:  
--==============================================   
/*Change History  
---------------------------------------------------------  
SrNo	Updated Date		UpdatedBy			DESC  
1       03 Dec 2025         Sunil Jadhav       Added MILES varciable for flexy miles range based on candidate prefrence 
2       04 Dec 2025         Sunil Jadhav    Updated the Logic for exact miles serach removed city and state if not ZIp Range 

*/  
--DECLARE
 @ZipCode        VARCHAR(30)= NULL, 
 @CityID         INT = NULL,  
 @StateID        INT = NULL,  
 @StartLatitude  FLOAT=NULL, 
 @StartLongitude FLOAT =NULL,
 @ZipCode1 VARCHAR(30)= NULL,
 @MILES           INT = NULL
 
AS
BEGIN
BEGIN TRY
SET NOCOUNT ON

DECLARE @GEO1   GEOGRAPHY 

IF @StartLatitude IS NOT NULL AND @StartLongitude IS NOT NULL 
BEGIN
     SET @GEO1 = GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326); 
 END
 ELSE BEGIN
            SET @ZipCode = @ZipCode1; 
         SELECT  
            @StartLatitude  = Latitude,
            @StartLongitude = Longitude
        FROM Zipcodemaster ZM WITH (NOLOCK)
             INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.ZipCodeID = ZM.ZipCodeID
        WHERE ZM.ZipCode = @ZipCode AND CountryID =1
    SET @GEO1 = GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326);
       END
          

SELECT DISTINCT  
           RM.RequirementID, 
           AD.StateName,
		   2 AS RequirementSourceID--SourcePros		   
    FROM RequirementMaster RM WITH (NOLOCK) 
         INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
         INNER JOIN JobTitleMaster    JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID 
         INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID 
         INNER JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID 
    WHERE  
        RM.CompanyID = 1 
        AND RST.StatusID IN (1, 6, 11, 10) 
        AND RM.RequirementJobDescription IS NOT NULL 
        AND RM.RequirementJobDescription <> '' 
        AND CAST(RM.CreatedDate AS DATE) >= CAST(DATEADD(MONTH, -3, GETDATE()) AS DATE) 
        AND ( (@ZipCode IS NOT NULL AND  
                     ROUND(@GEO1.STDistance(GEOGRAPHY::Point(ISNULL(AD.Latitude,0), ISNULL(AD.Longitude,0), 4326)) / 1609.344, 2) <= @MILES) 
             --OR (@CityID  IS NOT NULL AND AD.CityID =  @CityID) 
             --OR (@StateID IS NOT NULL AND AD.StateID = @StateID) 
             --OR (RM.IsRemoteLocation = 1) 
            )

	UNION ALL 
   SELECT DISTINCT JC_Zipcode.JobCollectionID AS RequirementID,
   JC_Zipcode.StateName,
   3  AS RequirementSourceID--DE
   FROM vw_JobCollectionWithLocationValueIndexed JC_Zipcode WITH (NOLOCK)   
   WHERE JC_Zipcode.ZipCode
       IN (Select Distinct ZipCode FROM Beta_vw_AddressDetail
              WHERE (ROUND(@GEO1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0), ISNULL(Longitude,0), 4326)) / 1609.344, 2)
                                <= @MILES))



END TRY 
BEGIN CATCH 
    EXEC dbo.uspErrorHandling;  
END CATCH; 
 
SET NOCOUNT OFF; 
END

GO

