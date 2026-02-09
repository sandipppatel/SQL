CREATE PROCEDURE [Usp_ML_Get_LatestRequirementListOnCreatedDate]
-- =============================================
-- Author: Sandip Patel
-- Create date: 09/26/2019
-- Description: Get latest Requirement, that is created withing 2 mins.
-- EXEC [Usp_ML_Get_LatestRequirementListOnCreatedDate] '2021-04-17'
/*
Client List
242 = Celgene Biotechnology company
225 = Gilead Sciences
106 = PFIZER --- Telon
227 = Pfizer (RCI) --- RCI 
249 = FACEBOOK
86 = NIKE
162 = Pitney Bowes
216 = Amerisource Bergen
115 = SANOFI
248 = BASF Chemicals company
23 = Exelon
255	= Procter & Gamble
39	= Johnson & Johnson
---218	= JNJ SOW
257	= Johnson Controls
--236	= JNJ
153	= Bristol-Myers Squibb
278	= Quest GRI
and RM.ClientID in (242 , 225 ,106 ,227 ,249 ,86 , 162 ,216 ,115 ,248 ,23, 255, 39, 257, 153, 278)
*/
-- =============================================
@dt DATETIME = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		  
              
           Select RequirementID, CreatedDate Into #Tmp from (
                     SELECT RequirementID , RM.CreatedDate
                     FROM RequirementMaster RM WITH (NOLOCK)
                     WHERE RM.CreatedDate >= @dt
				 AND NOT EXISTS (Select 1 from ResumeMatch R WITH(NOLOCK) WHERE RM.RequirementID = R.RequirementID )
				 AND NOT EXISTS(Select 1 from JobTitleMaster JTM WITH(NOLOCK) Where JTM.JobtitleID = 16309 and  JTM.JobtitleID= RM.JobtitleID)  
				 AND EXISTS (Select 1 from RequirementStatusTxn RST WITH (NOLOCK) WHERE RST.RequirementID = RM.RequirementID AND RST.Statusid  = 1)
				 AND Exists (SELECT 1  FROM RequirementUserTxn RUT1 WITH (NOLOCK)
						  WHERE RM.RequirementID = RUT1.RequirementID
						  AND (IsTLApproved =1 )
						  )
				AND  RM.ClientID <> 110
				AND RequirementID <> 40074
			)X
		  
		    

		  IF EXISTS
             (
                 SELECT 1
                 FROM #Tmp
             )
                 BEGIN

				
			 
				SELECT ROW_NUMBER() OVER(Partition By RequirementID Order by CreatedDate desc) Srno, RequirementID, CreatedDate INTO #Top5Req
				    From #Tmp 
					    ORDER BY CreatedDate DESC  

 
			  --Select top 5 RequirementID from #Top5Req Where Srno = 1 ORDER BY CreatedDate DESC  
			  DECLARE @CreatedDate Datetime  = null;
			  Select top 6 @CreatedDate = CreatedDate from #Top5Req Where Srno = 1 ORDER BY CreatedDate DESC  

			  Select top 5 RequirementID, @CreatedDate AS DT
						  from #Top5Req Where Srno = 1 ORDER BY CreatedDate DESC  
			 

				  DROP TABLE #Top5Req
                 END;
             ELSE
                 BEGIN
                     SELECT NULL AS RequirementID;
                  END;

				 DROP TABLE #Tmp
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
            SELECT NULL AS RequirementID;
         END CATCH;
     END;

GO

