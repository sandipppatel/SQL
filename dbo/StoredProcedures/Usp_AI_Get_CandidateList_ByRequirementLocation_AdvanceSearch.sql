

CREATE PROCEDURE [Usp_AI_Get_CandidateList_ByRequirementLocation_AdvanceSearch]
-- =============================================
-- Author     : Sandip Patel      
-- Create date: 9/16/2024      
-- Description: Get candidate list based on Requirements location and within 50 miles radius       
/*
	Parameters: Exec [Usp_AI_Get_CandidateList_ByRequirementLocation_AdvanceSearch] 
		@RequirementID	=	123452, 
		@Miles			=	50

Changed History
SrNo	Date		Updated By		Description
1		2024-12-19	Sandip Patel	Add Miles Logic. If job is Client: Quest Diagnostics and Job Title contains the 'Phlebotomist' then miles should be 25 only.
2		2024-12-19	Sandip Patel	Candidates are fetched, those are in same city of job received.


*/
-- ==============================================
--  DECLARE
@RequirementID INT = 0,
@Miles	INT = 50
 AS
BEGIN
--      BEGIN TRY
--        -- SET NOCOUNT ON added to prevent extra result sets from
--       SET NOCOUNT ON;
--       DECLARE @ZIPCodeID INT =0, @Zipcode varchar(15) = ''
--       DECLARE @GEO1 GEOGRAPHY  
--       DECLARE @StartLatitude FLOAT  
--       DECLARE @StartLongitude FLOAT

--            SELECT  @ZIPCodeID=ZCM.ZIPCodeID,@StartLatitude=zcm.Latitude,@StartLongitude=ZCM.Longitude , @Zipcode = ZCM.Zipcode
--            --,   RM.RequirementID, ISNULL(SM.StateID, 0) AS StateID,SM.StateName,CM.CityName, Zcm.ZIPCode,AM.Address1,AM.Address2,AM.AddressID, SM.CountryID
--               FROM  dbo.RequirementMaster AS RM WITH (NOLOCK) 
--                  INNER JOIN dbo.RequirementLocation AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID 
--                  INNER JOIN dbo.AddressMaster AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID 
--                  INNER JOIN dbo.ZIPCodeMaster AS ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
--                  INNER JOIN dbo.CityMaster AS CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID 
--                  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CM.StateID = SM.StateID
--               WHERE RM.RequirementID=@RequirementID 


--Select @ZIPCodeID,@StartLatitude,@StartLongitude

--   SET @geo1= CASE WHEN @StartLatitude IS NOT NULL THEN GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326) ELSE NULL END 

    

--   SELECT DISTINCT CM.CandidateID  --, ZM.ZIPCodeID, ZM.ZIPCode, ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2)
--        FROM CandidateMaster CM WITH (NOLOCK)
--		 INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
--         INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
--         INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID  
--         WHERE ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326))) / 1609.344, 2) <= @Miles  
--		  AND Cm.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE()) AND
--		  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CCT.CandidateID)
--		  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
--	      WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CCT.CandidateID)


--SET NOCOUNT OFF;
--    END TRY
--      BEGIN CATCH
--        EXEC dbo.uspErrorHandling
--      END CATCH;

   BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
		DECLARE @IsQuest int = 0 
		IF EXISTS(Select 1 FROM RequirementMaster RM WITH(NOLOCK)
				INNER JOIN JobTitleMaster JTM  WITH(NOLOCK) ON RM.JobtitleID = JTM.JobtitleID
				Where ClientID  = 278 and Contains(JTM.JobTitleText, 'Phlebotomist')
				AND RM.RequirementID = @RequirementID)
		BEGIN
			SET @miles = 25;
			SET @IsQuest = 1;
		END

       DECLARE @ZIPCodeID INT =0, @Zipcode varchar(15) = ''
		--   DECLARE @GEO1 GEOGRAPHY  
       DECLARE @StartLatitude FLOAT  
       DECLARE @StartLongitude FLOAT
	   DECLARE @CountryID INT  = 1
	   DECLARE @CityID INT  = 0 

            SELECT  @ZIPCodeID=ZCM.ZIPCodeID,@StartLatitude=zcm.Latitude,@StartLongitude=ZCM.Longitude , @Zipcode = ZCM.Zipcode, @CountryID = SM.CountryID
            --,   RM.RequirementID, ISNULL(SM.StateID, 0) AS StateID,SM.StateName,CM.CityName, Zcm.ZIPCode,AM.Address1,AM.Address2,AM.AddressID, SM.CountryID
				, @CityID = CM.CityID
               FROM  dbo.RequirementMaster AS RM WITH (NOLOCK) 
                  INNER JOIN dbo.RequirementLocation AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID 
                  INNER JOIN dbo.AddressMaster AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID 
                  INNER JOIN dbo.ZIPCodeMaster AS ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                  INNER JOIN dbo.CityMaster AS CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID 
                  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CM.StateID = SM.StateID
               WHERE RM.RequirementID=@RequirementID 

       IF OBJECT_ID('tempdb..#CandList') IS NOT NULL      
       BEGIN      
          DROP TABLE #CandList;      
       END   
   
		CREATE Table #CandList  (ID INT IDENTITY (1,1),CandidateID INT)    

--Select @ZIPCodeID,@StartLatitude,@StartLongitude
 IF (@StartLatitude <> 0 and @StartLongitude <> 0 and @StartLatitude is not null and @StartLongitude is not null) OR (@CityID > 0)
 BEGIN
	 -- SET @geo1= CASE WHEN @StartLatitude IS NOT NULL THEN GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326) ELSE NULL END 
		 DECLARE
		@RadiusInMiles FLOAT = @miles,
		@MinLatitude FLOAT,
		@MaxLatitude FLOAT,
		@MinLongitude FLOAT,
		@MaxLongitude FLOAT;

		SET @MaxLatitude = @StartLatitude + Sqrt(@RadiusInMiles * @RadiusInMiles / 4766.8999155991)
		SET @MinLatitude = 2 * @StartLatitude - @MaxLatitude
		SET @MaxLongitude = (@StartLongitude + Sqrt(@RadiusInMiles * @RadiusInMiles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))
		SET @MinLongitude = 2 * @StartLongitude - @MaxLongitude


	  INSERT INTO #CandList(CandidateID)
	  SELECT DISTINCT CM.CandidateID  --, ZM.ZIPCodeID, ZM.ZIPCode, ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2)
			FROM CandidateMaster CM WITH (NOLOCK)
			 INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
			 INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
			 INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID  
			  INNER JOIN dbo.CityMaster AS CMT WITH (NOLOCK) ON ZM.CityID = CMT.CityID 
                  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CMT.StateID = SM.StateID
			 WHERE --ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @RadiusInMiles 
			 ZM.Longitude BETWEEN @MinLongitude
								AND @MaxLongitude
								AND ZM.Latitude BETWEEN @MinLatitude
								AND @MaxLatitude
			  AND Cm.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE()) AND
			  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CCT.CandidateID)
			  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
			  WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CCT.CandidateID)
			  	AND 
	              NOT EXISTS(
	              SELECT 1 FROM Selection S WITH(NOLOCK)
	              INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
	              Where S.CandidateID = CM.CandidateID
		            AND Ms.ActionTaken >= 4
                        )
			  AND @CountryID = SM.CountryID

			IF @IsQuest = 1 
			BEGIN
				INSERT INTO #CandList(CandidateID)
				SELECT DISTINCT CM.CandidateID  --, ZM.ZIPCodeID, ZM.ZIPCode, ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2)
				FROM CandidateMaster CM WITH (NOLOCK)
				 INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
				 INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
				 INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID  
				  INNER JOIN dbo.CityMaster AS CMT WITH (NOLOCK) ON ZM.CityID = CMT.CityID 
					  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CMT.StateID = SM.StateID
				 WHERE Cm.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE()) AND
				  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CCT.CandidateID)
				  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
				  WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CCT.CandidateID)
				  AND 
					  NOT EXISTS(
					  SELECT 1 FROM Selection S WITH(NOLOCK)
					  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
					  Where S.CandidateID = CM.CandidateID
						AND Ms.ActionTaken >= 4
							)
				  AND @CityID = CMT.CityID
				  AND NOT EXISTS(Select 1  from #CandList CML WITH(NOLOCK) WHERE CML.CandidateID = CM.CandidateID)


			END




	END

	IF NOT EXISTS(Select 1 from #CandList)
	BEGIN
		--Select 'asaasassaas'
		SELECT -- ROW_NUMBER() OVER(Order by CM.CandidateID) ID,
		CM.CandidateID  
		FROM CandidateMaster CM WITH (NOLOCK) 
			INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
			 INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
			 INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID 
			  INNER JOIN dbo.CityMaster AS CMT WITH (NOLOCK) ON ZM.CityID = CMT.CityID 
                  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CMT.StateID = SM.StateID
			 WHERE  Cm.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE()) AND
			  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CM.CandidateID)
			  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
			  WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CM.CandidateID)
			  	AND 
	              NOT EXISTS(
	              SELECT 1 FROM Selection S WITH(NOLOCK)
	              INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
	              Where S.CandidateID = CM.CandidateID
		            AND Ms.ActionTaken >= 4
                        )
			  AND @CountryID = SM.CountryID
			  Order by Cm.ProfileUpdatedOn desc
	END
	ELSE
	BEGIN
	--Select 'sssssssssssssssssssssssssss'
		SELECT CandidateID FROM #CandList
	END


SET NOCOUNT OFF;
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;




END

GO

