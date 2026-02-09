

CREATE PROCEDURE [Usp_AI_Get_CandidateList_ByRequirementLocation_SGK]
-- =============================================
-- Author     : Sunil Jadhav
-- Create date: 6/6/2024
-- Description: Get candidate list based on Requirements location and within 50 miles radius 
-- Parameters: Exec[Usp_AI_Get_CandidateList_ByRequirementLocation] @RequirementID= 118621
--==============================================
--DECLARE
@RequirementID INT = 0
AS
BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
       DECLARE @ZIPCodeID INT =0, @Zipcode varchar(15) = ''
       DECLARE @GEO1 GEOGRAPHY  
       DECLARE @StartLatitude FLOAT  
       DECLARE @StartLongitude FLOAT

            SELECT  @ZIPCodeID=ZCM.ZIPCodeID,@StartLatitude=zcm.Latitude,@StartLongitude=ZCM.Longitude , @Zipcode = ZCM.Zipcode
            --,   RM.RequirementID, ISNULL(SM.StateID, 0) AS StateID,SM.StateName,CM.CityName, Zcm.ZIPCode,AM.Address1,AM.Address2,AM.AddressID, SM.CountryID
               FROM  dbo.RequirementMaster AS RM WITH (NOLOCK) 
                  INNER JOIN dbo.RequirementLocation AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID 
                  INNER JOIN dbo.AddressMaster AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID 
                  INNER JOIN dbo.ZIPCodeMaster AS ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                  INNER JOIN dbo.CityMaster AS CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID 
                  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CM.StateID = SM.StateID
               WHERE RM.RequirementID=@RequirementID 


--Select @ZIPCodeID,@StartLatitude,@StartLongitude

   SET @geo1= CASE WHEN @StartLatitude IS NOT NULL THEN GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326) ELSE NULL END 

    

  SELECT top 300 CM.CandidateID  --, ZM.ZIPCodeID, ZM.ZIPCode, ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2)
        FROM CandidateMaster CM WITH (NOLOCK)
		 INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
         INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
         INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID  
         WHERE ---ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= 50  
		  Cm.ProfileUpdatedOn >= DATEADD(month, -6, GETDATE()) AND
		  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CCT.CandidateID)
		  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
	      WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CCT.CandidateID)
		  Order by cm.ProfileUpdatedOn desc

SET NOCOUNT OFF;
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

