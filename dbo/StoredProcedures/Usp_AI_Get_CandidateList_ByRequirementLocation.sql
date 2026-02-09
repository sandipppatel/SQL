

CREATE PROCEDURE [dbo].[Usp_AI_Get_CandidateList_ByRequirementLocation]
-- =============================================
-- Author     : Sunil Jadhav
-- Create date: 6/6/2024
-- Description: Get candidate list based on Requirements location and within 50 miles radius 
-- Parameters: Exec[Usp_AI_Get_CandidateList_ByRequirementLocation] @RequirementID= 129702
--==============================================
--Changes History
--SrNo		Date		Updated by					Desc
--1		2024-09-19		Sandip Patel / Deepali		Changed the miles 60 instead of 50.
--2		2024-09-25		Sandip Patel / Deepali		If Candidates not found within a given miles then get last 2 years of candidates by req country matched.
--3		2024-12-05		Sandip Patel / Deepali		Not fetching candidate which are in  
--4		2024-12-19		Sandip Patel				Add Miles Logic. If job is Client: Quest Diagnostics and Job Title contains the 'Phlebotomist' then miles should be 25 only.
--5		2024-12-19		Sandip Patel				Candidates are fetched, those are in same city of job received.
--6		2025-03-17      Mehul Prajapati             Changed miles to 35
--7		2025-05-23		Sandip Patel				Add Code ---- Exluded those candidates are shortlisted in Last 30days and but include negative flag of candidate 
--8     2025-06-06      Sunil jadhav                removed rangamWorks candidate from select list by adding AND CP.PortalNameID NOT IN (15777) condition 
--9     2025-09-02      Sunil jadhav                Added IsRemoteLocation Filter to select all candidates for Remote jobs irespective of there location  
--DECLARE
@RequirementID INT = 0
AS
BEGIN
      BEGIN TRY
	  DECLARE @miles int = 35, @IsQuest int = 0 
	  DECLARE  @FlagID INT  
	  SELECT @FlagID=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='Flag.TalentShowCase'  

	  DECLARE @CompanyID INT =0
	  DECLARE @IsRemoteLocation INT =0

	SELECT @CompanyID =CompanyID
	  ,@IsRemoteLocation=IsRemoteLocation
	FROM RequirementMaster  WITH(NOLOCK) WHERE RequirementID = @RequirementID
	   

	  IF EXISTS(Select 1 FROM RequirementMaster RM WITH(NOLOCK)
				INNER JOIN JobTitleMaster JTM  WITH(NOLOCK) ON RM.JobtitleID = JTM.JobtitleID
				Where ClientID  = 278 and Contains(JTM.JobTitleText, 'Phlebotomist')
				AND RM.RequirementID = @RequirementID)
	  BEGIN
		SET @miles = 30;
		SET @IsQuest = 1;
	  END
		

        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
       DECLARE @ZIPCodeID INT =0, @Zipcode varchar(15) = ''
    --   DECLARE @GEO1 GEOGRAPHY  
       DECLARE @StartLatitude FLOAT  
       DECLARE @StartLongitude FLOAT
	   DECLARE @CountryID INT  = 1
	   DECLARE @CityID INT  = 1

            SELECT  @ZIPCodeID=ZCM.ZIPCodeID,@StartLatitude=zcm.Latitude,@StartLongitude=ZCM.Longitude , @Zipcode = ZCM.Zipcode, @CountryID = SM.CountryID
            --,   RM.RequirementID, ISNULL(SM.StateID, 0) AS StateID,SM.StateName,CM.CityName, Zcm.ZIPCode,AM.Address1,AM.Address2,AM.AddressID, SM.CountryID
				,@CityID = CM.CityID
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
   
		CREATE Table #CandList  (ID INT IDENTITY (1,1),CandidateID INT,CompanyID INT, TalentShowcaseCreatedDate datetime )    
IF @IsRemoteLocation =0
BEGIN
--Select @ZIPCodeID,@StartLatitude,@StartLongitude
 IF (@StartLatitude <> 0 and @StartLongitude <> 0 and @StartLatitude is not null and @StartLongitude is not null)  OR (@CityID > 0)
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


		INSERT INTO #CandList(CandidateID,CompanyID, TalentShowcaseCreatedDate)
		SELECT DISTINCT CM.CandidateID ,Cm.CompanyID, --, ZM.ZIPCodeID, ZM.ZIPCode, ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2)
					TalentShowcaseCreatedDate =  (Select CreatedDate from dbo.CandidateFlag CF1 WITH (NOLOCK) 
                WHERE CF1.CandidateID = CM.CandidateID and FlagID = @FlagID) 
			FROM CandidateMaster CM WITH (NOLOCK)
			 INNER JOIN CandidatePortal CP  WITH (NOLOCK) ON CM.CandidateID =CP.CandidateID 
			 INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
			 INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
			 INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID  
			 INNER JOIN dbo.CityMaster AS CMT WITH (NOLOCK) ON ZM.CityID = CMT.CityID 
                  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CMT.StateID = SM.StateID
			 WHERE --ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @miles  
			 ZM.Longitude BETWEEN @MinLongitude
								AND @MaxLongitude
								AND ZM.Latitude BETWEEN @MinLatitude
								AND @MaxLatitude
			  AND Cm.ProfileUpdatedOn >= DATEADD(YEAR, -3, GETDATE()) AND
			  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CCT.CandidateID)
			  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
			  WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CCT.CandidateID)
			  AND 
	              NOT EXISTS(
	              SELECT 1 FROM Selection S WITH(NOLOCK)
	              INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
	              Where S.CandidateID = CM.CandidateID 
		            AND Ms.ActionTaken between 4 and 7
					AND MS.ActionTakenDate > DATEADD(d, -30, getdate())	
                        )
			  AND @CountryID = SM.CountryID
			  AND CP.PortalNameID NOT IN (15777)

			IF @IsQuest = 1 
			BEGIN
				INSERT INTO #CandList(CandidateID,CompanyID,TalentShowcaseCreatedDate)
				SELECT DISTINCT CM.CandidateID ,CM.CompanyID, --, ZM.ZIPCodeID, ZM.ZIPCode, ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2)
				TalentShowcaseCreatedDate =  (Select CreatedDate from dbo.CandidateFlag CF1 WITH (NOLOCK) 
                WHERE CF1.CandidateID = CM.CandidateID and FlagID = @FlagID) 
				FROM CandidateMaster CM WITH (NOLOCK)
				 INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
				 INNER JOIN CandidatePortal CP  WITH (NOLOCK) ON CM.CandidateID =CP.CandidateID
				 INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
				 INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID  
				  INNER JOIN dbo.CityMaster AS CMT WITH (NOLOCK) ON ZM.CityID = CMT.CityID 
					  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CMT.StateID = SM.StateID
				 WHERE Cm.ProfileUpdatedOn >= DATEADD(YEAR, -3, GETDATE()) AND
				  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CCT.CandidateID)
				  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
				  WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CCT.CandidateID)
				  AND 
					  NOT EXISTS(
					  SELECT 1 FROM Selection S WITH(NOLOCK)
					  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
					  Where S.CandidateID = CM.CandidateID 
						AND Ms.ActionTaken between 4 and 7
						AND MS.ActionTakenDate > DATEADD(d, -30, getdate())	
							)
				  AND @CityID = CMT.CityID
				  AND NOT EXISTS(Select 1  from #CandList CML WITH(NOLOCK) WHERE CML.CandidateID = CM.CandidateID)
				   AND CP.PortalNameID NOT IN (15777)

			END


	END

	IF NOT EXISTS(Select 1 from #CandList)
	BEGIN
	--Select 'asaasassaas'
		SELECT ROW_NUMBER() OVER(Order by CM.CandidateID) ID, CM.CandidateID  
		FROM CandidateMaster CM WITH (NOLOCK) 
			INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
			 INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
			 INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID 
			  INNER JOIN dbo.CityMaster AS CMT WITH (NOLOCK) ON ZM.CityID = CMT.CityID 
                  INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CMT.StateID = SM.StateID
			LEFT JOIN dbo.CandidateFlag CF1 WITH (NOLOCK) ON CF1.CandidateID = CM.CandidateID and FlagID = @FlagID
			 WHERE  Cm.ProfileUpdatedOn >= DATEADD(YEAR, -3, GETDATE()) AND
			  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CM.CandidateID)
			  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
			  WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CM.CandidateID)
			  AND 
	              NOT EXISTS(
	              SELECT 1 FROM Selection S WITH(NOLOCK)
	              INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
	              Where S.CandidateID = CM.CandidateID 
						AND Ms.ActionTaken between 4 and 7
						AND MS.ActionTakenDate > DATEADD(d, -30, getdate())	
                        )			  	
			  AND @CountryID = SM.CountryID
			  AND Cm.CompanyID=@CompanyID
			  Order by CF1.CreatedDate DESC, Cm.ProfileUpdatedOn DESC
	END
	ELSE
	BEGIN
	--Select 'sssssssssssssssssssssssssss'
		SELECT t.ID, t.CandidateID  FROM #CandList t
		LEFT JOIN dbo.CandidateFlag CF1 WITH (NOLOCK) ON CF1.CandidateID = t.CandidateID and FlagID = @FlagID
		WHERE t.CompanyID =@CompanyID
		Order by CF1.CreatedDate DESC, t.ID ASC

	END
END
ELSE IF @IsRemoteLocation =1
BEGIN 
SELECT ROW_NUMBER() OVER(Order by CM.CandidateID) ID, CM.CandidateID  
		FROM CandidateMaster CM WITH (NOLOCK) 
			 INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON Cm.CandidateID=CCt.CandidateID
			 INNER JOIN AddressMaster AM WITH (NOLOCK)    ON AM.AddressID=CCT.AddressID  
			 INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)    ON  ZM.ZIPCodeID=AM.ZIPCodeID 
			 INNER JOIN dbo.CityMaster AS CMT WITH (NOLOCK) ON ZM.CityID = CMT.CityID 
             INNER JOIN dbo.StateMaster AS SM WITH (NOLOCK) ON CMT.StateID = SM.StateID
			 LEFT JOIN dbo.CandidateFlag CF1 WITH (NOLOCK) ON CF1.CandidateID = CM.CandidateID and FlagID = @FlagID
			 WHERE  Cm.ProfileUpdatedOn >= DATEADD(YEAR, -3, GETDATE()) AND
			  NOT Exists(Select 1 from [dbo].[vw_HiredCandidateList] V WITH(NOLOCK) Where V.CandidateID  = CM.CandidateID)
			  AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
			  WHERE CF.FlagID IN (8,11,14) and  CF.CandidateID  = CM.CandidateID)
			  AND NOT EXISTS(
	              SELECT 1 FROM Selection S WITH(NOLOCK)
	              INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
	              Where S.CandidateID = CM.CandidateID 
						AND Ms.ActionTaken between 4 and 7
						AND MS.ActionTakenDate > DATEADD(d, -30, getdate())	
                        )			  	
			  AND @CountryID = SM.CountryID
			  AND Cm.CompanyID=@CompanyID
			  Order by CF1.CreatedDate DESC, Cm.ProfileUpdatedOn DESC
END 


SET NOCOUNT OFF;
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

