
CREATE PROCEDURE [dbo].[Usp_AI_Get_RecruiterAssessedListForArtieV3]   
-- =============================================   
-- Author      : Sunil Jadhav   
-- Create date : 22-08-2024   
-- Description : Get List of requirements Assessed candidates those status are Open, On-Hold and Pipeline.    
-- Parameters : Exec [Usp_AI_Get_RecruiterAssessedListForArtieV3]   
-- ============================================= 
--CHANGE history  
--Sr.no     Name              date                 Change                                      resaon  
--1     Sunil Jadhav       06 Nov 2024     Get 2 latest requ in final result set           reduce execution time    
--2     
-- ============================================= 
AS   
BEGIN   
         BEGIN TRY   
             SET NOCOUNT ON;   
      
			DECLARE @Reqs table (ID INT IDENTITY (1,1),RequirementID int) 
 
			INSERT INTO @Reqs(RequirementID) 
			SELECT  RM.RequirementID  
				  FROM  DBO.RequirementMaster RM WITH (NOLOCK)     
							INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID   
							LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID   
							LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager   
							LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead   
							LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID   
							LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID   
							LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID   
							LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID   
							LEFT OUTER JOIN MSPMaster msp With(NOLOCK) on msp.MSPMasterid = cm.MSPMasterid    
							LEFT OUTER JOIN CategoryMaster CAT With(NOLOCK) on CAT.CategoryId = RM.CategoryId   
							LEFT OUTER JOIN ClubMaster Club With(NOLOCK) on CAT.Clubid = Club.Clubid   
							LEFT OUTER JOIN CountryMaster cnt With(NOLOCK) on cnt.Countryid = rm.Countryid    
				WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast(DateAdd(DAY, -15, Getdate()) as date)    
				  AND (SM.StatusID in (1,2,6,10,11,13,14 )) 
				  AND (IsTLApproved = 1)   
				  AND RM.RequirementJobDescription is not null    
				  ORDER BY CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as datetime) DESC 
    
			IF OBJECT_ID('tempdb.dbo.#ReqList') IS NOT NULL 
			   BEGIN 
					DROP TABLE dbo.#ReqList; 
			   END 
		    CREATE TABLE dbo.#ReqList(ID INT IDENTITY (1,1), RequirementID INT  )  
		    INSERT INTO #ReqList (S.RequirementID) 
			SELECT DISTINCT S.RequirementID 
        FROM Selection S WITH (NOLOCK) 
            LEFT JOIN [dbo].ResumeMatch rmd WITH (NOLOCK)  
                ON S.RequirementID = rmd.RequirementID  
                AND S.CandidateID = rmd.CandidateID  
                AND rmd.[source] IN ('RA') 
            INNER JOIN AIDataLake.DBO.CandidateInformationMetaData CI WITH (NOLOCK)  
                ON CI.CandidateID = S.CandidateID 
            INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK)  
                ON S.RequirementID = RM.RequirementID 
            INNER JOIN RequirementDates RD WITH (NOLOCK)  
                ON RD.RequirementID = RM.RequirementID 
            INNER JOIN @Reqs t  
                ON t.RequirementID = RM.RequirementID 
        WHERE  
         rmd.CandidateID IS NULL  
         AND CI.CandidateID IS NOT NULL 
         AND CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) AS DATE) >= CAST(DATEADD(DAY, -3, GETDATE()) AS DATE) 
      GROUP BY  
        S.RequirementID 
     HAVING  
       COUNT(S.CandidateID) > 5 
 
			--AND  S.RequirementID = 120830  

 
DECLARE @CTEReql table (ID Int IDENTITY (1,1),RequirementID INT ) 
 
			INSERT INTO @CTEReql (RequirementID)   
			   SELECT TOP 1000 RM.RequirementID   
				  FROM @Reqs RM 
				WHERE   
				   Exists(select 1 from [AIDataLake].[dbo].[RequirementsMetaData] aI with(NOLOCK) where aI.[RequirementID] = RM.RequirementID)   
				   AND ( NOT Exists(select 1 from TalentArbor.[dbo].ResumeMatch rmd with(NOLOCK) where rmd.[RequirementID] = RM.RequirementID AND [source]= 'RA')) 
                 ORDER BY RM.ID ASC 
	


DECLARE @FinalReqs TABLE (ID Int IDENTITY (1,1),RequirementID INT )				  
		INSERT INTO @FinalReqs(RequirementID) 
	 
				Select top 10 RequirementID from @CTEReql  
				   UNION ALL  
				SELECT RequirementID FROM #ReqList 

 DECLARE @RequirementIDRTN VARCHAR (MAX) =(SELECT 
                                               STUFF((
                                                   SELECT ',' + CAST(RequirementID AS VARCHAR)
                                                   FROM (
                                                       SELECT TOP 5 RequirementID
                                                       FROM @FinalReqs
                                                       WHERE RequirementID NOT IN (
                                                           SELECT RequirementID 
                                                           FROM ArtieRankingRequirementAttempts WITH (NOLOCK) 
                                                           WHERE ([AttemptCount] <= 10 AND [AttemptCount] IS NOT NULL)
														       AND ModifiedDate < DATEADD(HOUR, -2, GETDATE())
                                                       ) 
                                                       ORDER BY RequirementID DESC
                                                   ) AS Top5Reqs
                                                   FOR XML PATH('')
                                               ), 1, 1, ''))
                                   
 Exec [Beta_usp_IU_ArtieRankingRequirementAttempts] @RequirementIDS =@RequirementIDRTN

 

				   INSERT INTO ArtieRequirementProssesLog(RequirementID,ProssesDate)  
					SELECT TOP 5 RequirementID,GETDATE() 
                          FROM @FinalReqs
                            WHERE RequirementID NOT IN (SELECT RequirementID 
                                                           FROM ArtieRankingRequirementAttempts WITH (NOLOCK) 
                                                           WHERE ([AttemptCount] <= 15 AND [AttemptCount] IS NOT NULL)
                                                       )
								AND RequirementID NOT IN (Select RequirementID from ArtieRequirementProssesLog  WITH (NOLOCK) ) 
                            ORDER BY RequirementID DESC 
                      
          
 


  SELECT  Data AS RequirementID  FROM [dbo].[Split]( @RequirementIDRTN,',') 
   /* 
	IF OBJECT_ID('tempdb.dbo.#ReqList') IS NOT NULL 
	   BEGIN 
			DROP TABLE dbo.#ReqList; 
	   END 
   CREATE TABLE dbo.#ReqList( RequirementID INT  )  
   INSERT INTO #ReqList (S.RequirementID) 
	Select DISTINCT S.RequirementID FROM Selection S WITH(NOLOCK)  
		LEFT JOIN [dbo].ResumeMatch rmd with(NOLOCK) ON S.RequirementID = rmd.RequirementID and S.CandidateID = rmd.CandidateID AND rmd.[source] in ('RA') 
		INNER JOIN AIDataLake.DBO.CandidateInformationMetaData CI with(NOLOCK) ON CI.CandidateID =s.CandidateID   
					INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK)   ON S.RequirementID = RM.RequirementID   
					INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID   
	WHERE   rmd.CandidateID is null and CI.CandidateID is not null 
	AND CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast(DateAdd(DAY, -10, Getdate()) as date)    
	GRoup by S.RequirementID  
	  having  Count(S.CandidateID) > 5 
	--AND  S.RequirementID = 120830  
 
 
 
;with Reql as (   
   SELECT TOP 1000 RM.RequirementID   
      FROM  DBO.RequirementMaster RM WITH (NOLOCK)     
                INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID   
                LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID   
                LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager   
                LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead   
                LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID   
                LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID   
                LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID   
                LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID   
                LEFT OUTER JOIN MSPMaster msp With(NOLOCK) on msp.MSPMasterid = cm.MSPMasterid    
                LEFT OUTER JOIN CategoryMaster CAT With(NOLOCK) on CAT.CategoryId = RM.CategoryId   
                LEFT OUTER JOIN ClubMaster Club With(NOLOCK) on CAT.Clubid = Club.Clubid   
                LEFT OUTER JOIN CountryMaster cnt With(NOLOCK) on cnt.Countryid = rm.Countryid    
    WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast(DateAdd(DAY, -15, Getdate()) as date)    
      AND (SM.StatusID in (1)) 
      --AND (IsTLApproved = 1)   
      AND (IsTLApproved = 1) -- and (CM.ClientID = 355 )) 
      AND RM.RequirementJobDescription is not null   
      AND Exists(select 1 from [AIDataLake].[dbo].[RequirementsMetaData] aI with(NOLOCK) where aI.[RequirementID] = RM.RequirementID)   
	  AND ( NOT Exists(select 1 from TalentArbor.[dbo].ResumeMatch rmd with(NOLOCK) where rmd.[RequirementID] = RM.RequirementID AND [source]= 'RA')) 
 
 
  --    AND ( 
		--	CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast(DateAdd(DAY, -5, Getdate()) as date) 
		--		OR 
		--	(CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  < cast(DateAdd(DAY, -5, Getdate()) as date)  
		--	AND  
		--	NOT Exists(select 1 from TalentArbor.[dbo].RequirementAttemptDetail rmd1 with(NOLOCK)  
		--		where rmd1.[RequirementID] = RM.RequirementID and AttemptCount >= 10) 
		--		) 
		--) 
 
 
    ) , Reqs as( 
	 
    Select top 10 RequirementID from Reql   
       UNION ALL  
	SELECT RequirementID FROM #ReqList 
 
	) 
	Select RequirementID FROM Reqs Order by RequirementID desc 
 */ 
 
 
 
    END TRY   
    BEGIN CATCH   
        EXEC dbo.Usperrorhandling;   
    END CATCH;   
END;

GO

