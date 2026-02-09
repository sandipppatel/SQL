CREATE PROCEDURE [Beta_Usp_Service_DailyPerformanceSummary_Body_NewClient]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 29-SEPT-2023  
-- Description : Summary of Daily Performance Report New Client for email body  
-- EXEC [Beta_Usp_Service_DailyPerformanceSummary_Body_NewClient] '01/05/2022','01/05/2022'  
  
-- Remove top ten submission and Top ten Requirement Table   
-- Added Performancy Summary   
--i. This table should reflect only top new 15, recently added requirements.  
--ii. New Requirement column reflects the recently added requirements only .  
--iii. Total Requirement column reflects the number of total requirement present against the particular client.   
--iv. New Submission column reflects the number of submission made against the new requirement on each day. (It should not contain earlier days data)   
--v. Total Submission column reflects the number of total submission made against the total Requirement.  
--vi. Total Position column reflects the number of total position opened against the total requirement.   
--vii. Total Slot column reflects the number of total slots available against the total requirement.   
  
--New Client Summary  
--i. This table should contain maximum 10 row not more than that.   
--ii. This table should contain last 90 days data.  
--1. EXAMPLE 1:  
--  a.  If new created clients in last 90 days are 15 , than this table should reflect only 10 clients which are most recently created.   
--2. EXAMPLE 2:   
--  a. If new created clients in last 90 days are only 3, than this table should reflect 3 rows only.   
  
--Client Type - 3 OnBoarded  
  
  
--Added By sweta -22june -- Change in response rate formula  
--Response Rate =  
--Answered * 100 / (New Req - (Cancelled + Decline + Template +Pipeline +On hold – Spotlight call)  
  
-- =============================================  
  
@StartDate DATETIME = NULL, --'2016-12-27 00:00:00.000'  
@EndDate   DATETIME = NULL --'2017-1-2 00:00:00.000'  
AS  
     BEGIN  
         BEGIN TRY  
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  
             SET NOCOUNT ON;  
     --DECLARE @StartDate DATETIME = NULL, @EndDate   DATETIME = NULL   
  
  DECLARE @ClientTypeOnBoard INT=3,@CompanyID INT=1  
            DECLARE @Hired INT=0, @InProgress INT=0, @InterviewPending INT=0, @InterviewCompleted INT=0  
   ,@TotalRequirement int=0, @TotalCancled int=0, @TotalRequirementHold int=0,  
   @TotalAnswered int=0,@SubmissionPercentage int=0,@TotalSubmission INT=0  
     
        
     
     --SET @EndDate = GETDATE()    
     IF @StartDate IS NULL  
                 BEGIN  
                     SET @StartDate = DATEADD(DD, -1, GETDATE());  
                 END;  
             IF @EndDate IS NULL  
                 BEGIN  
                     SET @EndDate = GETDATE();  
                 END;  
  
             DECLARE @daydiff INT= DATEDIFF(day, @StartDate, @EndDate);  
             --set @StartDate='09/26/2017'  
             --set @EndDate='09/26/2017'  
  
             --mail body total submission  
    DECLARE @mainMessage VARCHAR(100)='Rangam Overall Metrics'  
    IF(@daydiff=0)  
    BEGIN  
     SET @mainMessage='Rangam Overall Metrics  ('+CONVERT(VARCHAR(25),@StartDate,106)+')'  
    END  
   ELSE  
    BEGIN  
     SET @mainMessage='Rangam Overall Metrics  ('+CONVERT(VARCHAR(25),@StartDate,106)+' To '+CONVERT(VARCHAR(25),@EndDate,106)+ ')'  
    END  
      
  
    DECLARE @ReqMessageNew VARCHAR(500)
		='#TotalRequirement# new reqs, #TotalCancled# canceled, #TotalRequirementHold# on hold, #TotalDeclined# Declined,#TotalPipelined# Pipelined,#TotalOnHoldSpotlightcall# On Hold-Spotlight Call' 
		-- Updated By sweta as per request from Sneha  
             DECLARE @AnsMessageNew VARCHAR(500)='#TotalAnswered# Reqs Answered same day with #SubmissionPercentage#% Response Rate'      
    DECLARE @SubMessageNew VARCHAR(500)='#TotalSubmission# Submissions'  
      
    DECLARE @InterviewMessageNew VARCHAR(500)='#TotalInterviewRequest#  Interview Request /#TotalInterviewCompleted# Interviews Completed'  
    DECLARE @HiresMessageNew VARCHAR(500)='#TotalOffer# Offers / #TotalHires# Hire'  
  
    --DECLARE @ReqMessage VARCHAR(500)= 'Received #TotalRequirement# new Requirements #TotalAnswered# have been answered - #SubmissionPercentage#% same day participation.';  
    --         DECLARE @SubMessage VARCHAR(500)= 'Total #TotalSubmission# submissions, #PRSubmission# submissions were made within 24 hours - #SummaryPercentage#% turnaround ratio. ( Target 80%)';  
    --         DECLARE @PipeLineCandidate VARCHAR(500)= '#TotalCount# New candidates added into the system across Pipeline requirements today.';  
               
  
    DECLARE @TotalDeclined INT  = 0   
    DECLARE @TotalPipelined INT  = 0  -- Added By Sweta to display total Piplined Reqs  
     DECLARE @TotalOnHoldSpotlightCall INT  = 0   
     
      
    --SET @StartDate=dateadd(d, datediff(d, 0, @StartDate), 0)  
    --SET @EndDate=DATEADD(ms, 86399997,@EndDate)  
  
       
    --IF @daydiff > 1  
    --             BEGIN  
    --                 SET @ReqMessageNew = '';  
    --                 SET @AnsMessageNew = '';  
    --  SET @SubMessageNew = '';  
    --  SET @InterviewMessageNew = '';  
    --  SET @HiresMessageNew = '';  
    --             END;  
  
          
    SELECT  @TotalDeclined = isnull(count(0),0)  
          FROM requirementmaster TP WITH(NOLOCK)  
          INNER JOIN RequirementStatusTxn ST WITH(NOLOCK)  
          on ST.RequirementID=TP.RequirementID  
           LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = TP.RequirementID             
          INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = TP.ClientID  
           WHERE CONVERT(DATE, isnull(RD.CreatedDate, isnull(TP.ModifiedDate, TP.CreatedDate))) BETWEEN @StartDate AND @EndDate    
          AND ST.statusID in (8)--Template,Declined  
          AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
      
    
   
     SELECT @TotalRequirement= COUNT(0)  
        FROM TempRequirementPerformance TP WITH(NOLOCK)   
        INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TP.RequirementID  
        INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID              
        WHERE CAST(TP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
        AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
          
      
     SELECT @TotalCancled= isnull(count(0),0)  
          FROM requirementmaster TP WITH(NOLOCK)  
          INNER JOIN RequirementStatusTxn ST WITH(NOLOCK)  
          on ST.RequirementID=TP.RequirementID  
           LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = TP.RequirementID  
           INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = TP.ClientID  
           WHERE CONVERT(DATE, isnull(RD.CreatedDate, isnull(TP.ModifiedDate, TP.CreatedDate))) BETWEEN @StartDate AND @EndDate    
           AND ST.statusID=5  
           AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
              
    SELECT @TotalRequirementHold=isnull( COUNT(0),0)  
          FROM requirementmaster TP WITH(NOLOCK)  
          INNER JOIN RequirementStatusTxn ST WITH(NOLOCK)  
          on ST.RequirementID=TP.RequirementID  
           LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = TP.RequirementID  
           INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = TP.ClientID  
           WHERE CONVERT(DATE, isnull(RD.CreatedDate, isnull(TP.ModifiedDate, TP.CreatedDate))) BETWEEN @StartDate AND @EndDate    
          AND ST.statusID=2--Canceled  
          AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
       
     DECLARE @TotalTemplateAndDeclined int=0       
     SELECT  @TotalTemplateAndDeclined=isnull(count(0),0)  
          FROM requirementmaster TP WITH(NOLOCK)  
          INNER JOIN RequirementStatusTxn ST WITH(NOLOCK)  
          on ST.RequirementID=TP.RequirementID  
           LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = TP.RequirementID  
           INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = TP.ClientID  
           WHERE CONVERT(DATE, isnull(RD.CreatedDate, isnull(TP.ModifiedDate, TP.CreatedDate))) BETWEEN @StartDate AND @EndDate    
          AND ST.statusID in(7,8)--Template,Declined  
          AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
  
          --Added By Sweta To Calculate Total Pipelined Reqs  
     SELECT @TotalPipelined=isnull( COUNT(0),0)  
          FROM requirementmaster TP WITH(NOLOCK)  
          INNER JOIN RequirementStatusTxn ST WITH(NOLOCK)  
          on ST.RequirementID=TP.RequirementID  
           LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = TP.RequirementID  
           INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = TP.ClientID  
           WHERE CONVERT(DATE, isnull(RD.CreatedDate, isnull(TP.ModifiedDate, TP.CreatedDate))) BETWEEN @StartDate AND @EndDate    
          AND ST.statusID=10--Pipelined  
          AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
         --End  
     --Added By Sweta for OnHold Spotlight Call   
     SELECT @TotalOnHoldSpotlightCall=isnull( COUNT(0),0)  
          FROM requirementmaster TP WITH(NOLOCK)  
          INNER JOIN RequirementStatusTxn ST WITH(NOLOCK)  
          on ST.RequirementID=TP.RequirementID  
           LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = TP.RequirementID  
           INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = TP.ClientID  
           WHERE CONVERT(DATE, isnull(RD.CreatedDate, isnull(TP.ModifiedDate, TP.CreatedDate))) BETWEEN @StartDate AND @EndDate    
          AND ST.statusID=13--OnHold-Spotlight call  
          AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
      
	  Select * from StatusMaster
    SELECT @TotalAnswered =  
    SUM (  
    CASE WHEN Submission > 0 AND StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
      THEN 1   
    ELSE 0 END)  
    --(isnull(COUNT(0),0)-SUM(CASE  
    --     WHEN Submission = 0  
    --      THEN 1  
    --                                ELSE 0  
    --                                END)),  
       -- Added By sweta -22june -- Change in response rate formula  
                      
                  FROM TempRequirementPerformance TP  
      INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TP.RequirementID  
      INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID   
                  WHERE CAST(TP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)   
      AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
  
     --Added By sweta & sandip 26 July2022  
      SELECT @SubmissionPercentage=(@TotalAnswered * 100) / CASE WHEN @TotalRequirement = 0 or @TotalRequirement is null Then 1 else   
         (@TotalRequirement-(@TotalCancled+@TotalTemplateAndDeclined+@TotalPipelined+@TotalOnHoldSpotlightCall)) END  
  
                  FROM TempRequirementPerformance TP  
      INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TP.RequirementID  
      INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID   
                  WHERE CAST(TP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)   
      AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
       
   SELECT @InterviewPending = COUNT(0)  
   FROM [VW_Interview] IntC  
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = IntC.ClientID   
   WHERE InterviewResultID = 1 ----- Pending  
     AND CAST(InterviewDateTime as DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate  AS DATE)  
     AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
               
      
  
   SELECT @InterviewCompleted = COUNT(0)  
   FROM [VW_Interview] IntC  
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = IntC.ClientID  
   WHERE InterviewResultID = 3 ----- Completed  
      AND CAST(InterviewDateTime as DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate  AS DATE)  
      AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
  
   SELECT @InProgress =  COUNT(1)   
   FROM [dbo].[VW_OnBorading]  OnB  
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = OnB.ClientID  
   WHERE CAST(ActionTakenDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate  AS DATE)  
   AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
  
   SELECT @Hired = COUNT(0)  
    FROM VW_Hired vh   
    INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = vh.ClientID    
    WHERE CAST(vh.ActionTakenDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
    AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
       
     
     
   --SELECT @TotalSubmission=COUNT(0)   
   -- FROM VW_Submission vs  
   -- WHERE CAST(vs.ActionTakenDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
   --Updated By Sweta - 10 oct 2022-- to match the counts with clubwise Submission Overall  
   SELECT @TotalSubmission=SUM(CASE WHEN VS.SubmissionID > 0 THEN 1 ELSE 0 END)        
      FROM TempRequirementPerformance TRP   
      RIGHT JOIN VW_Submission VS WITH(NOLOCK) ON TRP.RequirementID=VS.RequirementID  
      INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TRP.RequirementID  
      INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID   
      WHERE    CAST(VS.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
        AND VS.SubmissionStatus =2    
        AND TRP.StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
        AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
         
  
  
     
   SELECT @ReqMessageNew =REPLACE(@ReqMessageNew, '#TotalRequirement#',isnull(@TotalRequirement,0))            
   SELECT @ReqMessageNew =REPLACE(@ReqMessageNew, '#TotalRequirementHold#',isnull(@TotalRequirementHold,0))  
   SELECT @ReqMessageNew =REPLACE(@ReqMessageNew, '#TotalCancled#',isnull(@TotalCancled,0))  
   SELECT @ReqMessageNew =REPLACE(@ReqMessageNew, '#TotalDeclined#',isnull(@TotalDeclined,0))  
   SELECT @ReqMessageNew =REPLACE(@ReqMessageNew, '#TotalPipelined#',isnull(@TotalPipelined,0))  
   SELECT @ReqMessageNew =REPLACE(@ReqMessageNew, '#TotalOnHoldSpotlightcall#',isnull(@TotalOnHoldSpotlightCall,0))  
     
   SELECT @AnsMessageNew =REPLACE(@AnsMessageNew, '#TotalAnswered#', isnull(@TotalAnswered,0))  
   SELECT @AnsMessageNew =REPLACE(@AnsMessageNew, '#SubmissionPercentage#',isnull(@SubmissionPercentage,0))  
          
  
   SELECT @SubMessageNew =REPLACE(@SubMessageNew, '#TotalSubmission#', ISNULL(@TotalSubmission,0))    
     
   SELECT @InterviewMessageNew =REPLACE(REPLACE(isnull(@InterviewMessageNew,0), '#TotalInterviewRequest#',isnull(@InterviewPending,0)),'#TotalInterviewCompleted#',isnull(@InterviewCompleted,0))     
     
   SELECT @HiresMessageNew =REPLACE(REPLACE(@HiresMessageNew, '#TotalOffer#',isnull(@InProgress,0)),'#TotalHires#',isnull(@Hired,0))  
  
  
   DECLARE @PipeLineCandidate VARCHAR(500)= '#TotalCount# New candidates added into the system across Pipeline requirements today.';  
  
   SELECT @PipeLineCandidate=REPLACE(@PipeLineCandidate, '#TotalCount#', LTRIM(RTRIM(STR(COUNT(0)))))  
                      FROM CandidateFlag  
                      WHERE FlagID = 18  
                      AND CAST(CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
  
   --Added By Sweta To display the note below  
   DECLARE @NoteMessage VARCHAR(1000)='Requirement count and Response rate does not consider cancelled,declined,pipelined,template,cancellation due to COVID-19 and on hold - spotlight call requirements'  
    SELECT 1 AS SNO,@mainMessage as Messsage  
   UNION ALL  
    SELECT 2 AS SNO,Messsage = @ReqMessageNew                        
   UNION ALL  
    SELECT 3 AS SNO,Messsage = @AnsMessageNew                                     
            UNION ALL  
    SELECT 4 AS SNo,Messsage = @SubMessageNew     
   --UNION ALL  
   -- SELECT 5 AS SNo,Messsage = @SubMessageNewToday                       
            UNION ALL   
    SELECT 6 as SNo,Messsage = @InterviewMessageNew  
   UNION ALL   
    SELECT 7 as SNo,Messsage = @HiresMessageNew  
   UNION ALL   
    SELECT 8 as SNO,Messsage = @PipeLineCandidate  
   UNION ALL   
    SELECT 9 as SNO,Messsage = @NoteMessage -- Added By Sweta Rana  
  
     --Sweta Rana -- 9-3-2020  
             --PERFORMANCE SUMMARY  
             IF OBJECT_ID('tempdb..#TempRequirementList') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #TempRequirementList;  
                 END;  
  
    CREATE TABLE #TempRequirementList(  
        ClientName varchar(100),  
        NewRequirement INT,  
        TotalRequirement INT,  
        NewSubmission INT,  
        TotalSubmission INT,  
        TotalPosition INT,  
        TotalSlot INT,  
        ClientID INT)  
  
      IF OBJECT_ID('tempdb..#TempClientList') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #TempClientList;  
                 END;  
  
   CREATE TABLE #TempClientList(  
        ClientName varchar(100),  
        ClientCreatedDate Datetime,  
        TotalRequirement INT,  
        TotalSubmisison INT,  
        TotalPositionOpen INT,  
        TotalSlot INT,  
        ClientID INT)  
      
  
            ;WITH NewRequirements  
                  AS (SELECT TOP 15 COUNT(RM.RequirementID) AS NewRequirementCount,  
                                    RM.ClientID,  
                                    CM.ClientName  
                                    --CAST(RM.CreatedDate AS DATE) AS CreatedDate  
                      FROM RequirementMaster RM  
                           INNER JOIN ClientMaster CM ON RM.ClientID = CM.ClientID  
                           INNER JOIN RequirementStatusTxn RST ON RM.RequirementID = RST.RequirementID  
                      WHERE CAST(RM.CreatedDate AS DATETIME) BETWEEN CAST(@StartDate AS DATETIME) AND CAST(@EndDate AS DATETIME)  
                            AND RM.ClientID <> 110  
                            AND RST.StatusID = 1  
        AND CM.ClientTypeID=@ClientTypeOnBoard  
        AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
                      GROUP BY RM.ClientID,  
                               --CAST(RM.CreatedDate AS DATE),  
                               CM.ClientName  
                      ORDER BY NewRequirementCount DESC),  
                  TotalRequirements  
                  AS (SELECT NR.ClientID AS ClientID,  
                             COUNT(RM.RequirementID) AS TotalRequirement  
                      FROM NewRequirements NR  
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON NR.ClientID = RM.ClientID  
                           INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                      WHERE RST.StatusID = 1  
                      GROUP BY NR.ClientID),  
                  SubmissionCountList  
                  AS (SELECT RM.ClientID,  
                             COUNT(0) AS Submissioncount  
                      FROM RequirementMaster RM WITH (NOLOCK)  
                           LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID  
                           LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                           LEFT JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
                           LEFT JOIN SingleSelection AS SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID  
                           LEFT JOIN MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                           LEFT JOIN SubmissionTXN AS ST WITH (NOLOCK) ON MS.MultipleSelectionID = ST.MultipleSelectionID  
                           LEFT JOIN SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID  
                           LEFT JOIN UserMaster UM WITH (NOLOCK) ON MS.UserID = UM.UserID           
                      WHERE RM.ClientID <> 110  
                            AND RST.StatusID = 1  
                            AND MS.ActionTaken = 3  
                            AND SM.SubmissionStatus = 2  
                            AND SS.ActionID >= 3  
        AND CM.ClientTypeID=@ClientTypeOnBoard -- OnBoarded  
                            AND CAST(MS.ActionTakenDate AS DATETIME) BETWEEN CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME) AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)  
        AND CAST(RM.CreatedDate AS DATETIME) BETWEEN CAST(@StartDate AS DATETIME) AND CAST(@EndDate AS DATETIME)  
        AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
                      GROUP BY RM.ClientID),  
                  NewSubmissionCountList  
                  AS (SELECT NR.ClientID,  
                             ISNULL(Submissioncount, 0) AS NewSubmissioncounts  
                      FROM NewRequirements NR  
                           LEFT JOIN SubmissionCountList SCL WITH (NOLOCK) ON NR.ClientID = SCL.ClientID),  
                  TotalSubmissionCountList  
                  AS (SELECT RM.ClientID,  
                             COUNT(0) AS TotalSubmissioncount  
                      FROM RequirementMaster RM WITH (NOLOCK)  
                           LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID  
                           LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                           LEFT JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
                           LEFT JOIN SingleSelection AS SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID  
                           LEFT JOIN MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                           LEFT JOIN SubmissionTXN AS ST WITH (NOLOCK) ON MS.MultipleSelectionID = ST.MultipleSelectionID  
                           LEFT JOIN SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID  
                           LEFT JOIN UserMaster UM WITH (NOLOCK) ON MS.UserID = UM.UserID  
                      WHERE RM.ClientID <> 110  
                            AND RST.StatusID = 1  
                            AND MS.ActionTaken = 3  
                            AND SM.SubmissionStatus = 2  
                            AND SS.ActionID >= 3  
        AND CM.ClientTypeID=@ClientTypeOnBoard  
        AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
                      GROUP BY RM.ClientID),  
                  TotalPositionOpenedList  
                  AS (SELECT RM.ClientID,  
                             SUM(PositionsOpened) AS TotalPS,  
                             SUM(RM.Slots) AS TotalSlots  
                      FROM RequirementMaster RM WITH (NOLOCK)  
                           LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
         LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID  
                      WHERE RST.StatusID = 1   
       AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)   
                      GROUP BY RM.ClientID)  
  
    INSERT INTO  #TempRequirementList  
                  SELECT   
                         NR.ClientName,  
                         ISNULL(NewRequirementCount, 0),  
                         ISNULL(TR.TotalRequirement, 0),  
                         ISNULL(NewSubmissioncounts, 0),  
                         ISNULL(TotalSubmissioncount, 0),  
                         ISNULL(TotalPS, 0),  
                         ISNULL(TotalSlots, 0),  
     NR.ClientID  
                    
                  FROM NewRequirements NR  
                       LEFT JOIN TotalRequirements TR WITH (NOLOCK) ON NR.ClientID = TR.ClientID  
                       LEFT JOIN NewSubmissionCountList NSCL WITH (NOLOCK) ON NR.ClientID = NSCL.ClientID  
                       LEFT JOIN TotalSubmissionCountList TSCL WITH (NOLOCK) ON NR.ClientID = TSCL.ClientID  
                       LEFT JOIN TotalPositionOpenedList TPOL WITH (NOLOCK) ON NR.ClientID = TPOL.ClientID;  
  
  
   IF (SELECT COUNT(*) FROM #TempRequirementList) = 0  
    BEGIN   
    INSERT INTO #TempRequirementList  
    SELECT   
       'No Client',0,0,0,0,0,0,0  
         
    END  
  
   SELECT * FROM #TempRequirementList  
  
             --NEW CLIENT SUMMARY  
   ;WITH  NewClientList AS( SELECT TOP 10 ClientName,  
                           CAST(CM.CreatedDate AS  DATE) AS ClientCreatedDate,  
                           TotalRequirement =  
             (  
                 SELECT ISNULL(COUNT(0), 0)  
                 FROM TempRequirementPerformance TR WITH (NOLOCK)  
                 WHERE TR.ClientName = CM.ClientName  
                       AND CAST(TR.CreatedDate AS  DATETIME) BETWEEN CAST(@StartDate AS DATETIME) AND CAST(@EndDate AS DATETIME)  
             ),  
                           TotalSubmisison =  
             (  
                 SELECT ISNULL(SUM(Submission), 0)  
                 FROM TempRequirementPerformance TR WITH (NOLOCK)  
                 WHERE TR.ClientName = CM.ClientName  
                       AND CAST(TR.CreatedDate AS   DATETIME) BETWEEN CAST(@StartDate AS DATETIME) AND CAST(@EndDate AS DATETIME)  
             ),  
                           TotalPositionOpen =  
             (  
                 SELECT ISNULL(SUM(PositionsOpened), 0)  
                 FROM TempRequirementPerformance TR WITH (NOLOCK)  
                 WHERE TR.ClientName = CM.ClientName  
                       AND CAST(TR.CreatedDate AS DATETIME) BETWEEN CAST(@StartDate AS DATETIME) AND CAST(@EndDate AS DATETIME)  
             ),  
                           TotalSlot =  
             (  
                 SELECT ISNULL(SUM(Slots), 0)  
                 FROM TempRequirementPerformance TR WITH (NOLOCK)  
                 WHERE TR.ClientName = CM.ClientName  
                       AND CAST(TR.CreatedDate AS         DATETIME) BETWEEN CAST(@StartDate AS DATETIME) AND CAST(@EndDate AS DATETIME)  
             ),  
     CM.ClientID  
             FROM ClientMaster CM WITH (NOLOCK)  
             WHERE --CreatedDate > DATEADD(MONTH, -3, GETDATE())  
    CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
                   AND IsActive = 1  
             ORDER BY CreatedDate DESC)  
  
    INSERT INTO  #TempClientList  
                  SELECT   
                         NC.ClientName,  
     NC.ClientCreatedDate,  
                         ISNULL(NC.TotalRequirement, 0),  
                         ISNULL(NC.TotalSubmisison, 0),  
                         ISNULL(NC.TotalPositionOpen, 0),  
                         ISNULL(NC.TotalSlot, 0),  
     NC.ClientID  
        FROM NewClientList NC WITH(NOLOCK)  
  
   IF (SELECT COUNT(*) FROM #TempClientList) = 0  
    BEGIN   
    INSERT INTO #TempClientList  
    SELECT   
       'No Client',GETDATE(),0,0,0,0,0         
    END  
  
    SELECT * from #TempClientList  
  
    --ClubWise  
     
   ;WITH A AS (SELECT ClubName,  
Count(0) as Requirement,  
Answered=SUM (CASE WHEN TRP.Submission > 0 THEN 1 ELSE 0 END),  
Positions=SUM(TRP.PositionsOpened),   
Submission=SUM (CASE WHEN TRP.Submission > 0 THEN TRP.Submission ELSE 0 END)  
--Shortlisted=SUM (CASE WHEN TRP.Shortlisted > 0 THEN TRP.Shortlisted ELSE 0 END),  
--Interview=SUM (CASE WHEN TRP.Interview > 0 THEN TRP.Interview ELSE 0 END),  
--Offers=SUM (CASE WHEN TRP.OfferReceived > 0 THEN TRP.OfferReceived ELSE 0 END),  
--Hires=SUM (CASE WHEN TRP.OfferAccepted > 0 THEN TRP.OfferAccepted ELSE 0 END)  
--SubmissionOverAll=SUM(TRP.Submission)  
  
  
FROM TempRequirementPerformance TRP  
    INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TRP.RequirementID  
    INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID   
                  WHERE CAST(TRP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
      AND StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
      AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
      GROUP BY ClubName           
      ),  
 S AS (SELECT    
ClubName,  
TotalDeclined=SUM(CASE WHEN StatusName='Declined' THEN 1 ELSE 0 END),  
TotalTemplate=SUM(CASE WHEN StatusName='Template' THEN 1 ELSE 0 END),  
TotalCancelled=SUM(CASE WHEN StatusName='Cancelled' THEN 1 ELSE 0 END),  
TotalPipeline=SUM(CASE WHEN StatusName='Pipelined' THEN 1 ELSE 0 END),  
TotalOnHoldSpotlight=SUM(CASE WHEN StatusName='TotalOnHoldSpotlight' THEN 1 ELSE 0 END)  
FROM TempRequirementPerformance TRP  
INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TRP.RequirementID  
    INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID   
                  WHERE CAST(TRP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
      AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
      --AND StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call')   
      GROUP BY ClubName ),  
  
T AS (  
SELECT TRp.ClubName,  
       Count(0) as Submissions  
       ,SUM(CASE WHEN VS.SubmissionID > 0 THEN 1 ELSE 0 END) as SubmissionsOverall       
      FROM TempRequirementPerformance TRP   
      RIGHT JOIN VW_Submission VS WITH(NOLOCK) ON TRP.RequirementID=VS.RequirementID  
      INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = VS.ClientID  
      WHERE    CAST(VS.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
        AND VS.SubmissionStatus =2    
        AND TRP.StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
        AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
       Group By TRP.ClubName  
        
         )  
       
 SELECT T.ClubName,A.Requirement,Answered,  
 ResponseRate=STR( CASE WHEN ISNULL(Requirement,0) > 0 --Updated By Sweta on Request to Sneha's formula  
              THEN (ISNULL(max(Answered),0)*100) / CASE WHEN Requirement is null OR Requirement = 0 then 1 else Requirement END  
               ELSE 0 END) + '%' ,  
 Positions,Submission,SubmissionsOverall,TotalDeclined,TotalTemplate,TotalCancelled,TotalPipeline,TotalOnHoldSpotlight  
 --,Shortlisted,Interview,Offers,Hires,  
 FROM A WITH(NOLOCK)  
 LEFT JOIN S WITH(NOLOCK) ON A.ClubName=S.ClubName  
 LEFT JOIN T WITH(NOLOCK) ON A.ClubName=T.ClubName  
 AND T.ClubName=S.ClubName  
 GROUP By T.ClubName,A.Requirement,Answered,Positions,Submission,SubmissionsOverall,TotalDeclined,TotalTemplate,TotalCancelled,TotalPipeline,TotalOnHoldSpotlight  
  
    --end of club wise  
      
    -- start of service delivery manager wise   
    ;WITH A AS (  
  
  SELECT   
   CASE WHEN SDM.UserID=55 THEN 'No Assign' ELSE SDM.DisplayUserName END as ServiceDeleiveryManager,  
   Count(0) as Requirement,  
   Answered=SUM (CASE WHEN ISNULL(TRP.Submission,0) > 0 THEN 1 ELSE 0 END),  
   Positions=SUM(ISNULL(TRP.PositionsOpened,0)),   
   Submission=SUM (CASE WHEN TRP.Submission > 0 THEN TRP.Submission ELSE 0 END)  
  
   FROM UserMaster SDM  WITH(NOLOCK)  
   LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON SDM.UserID=TRP.ServiceDeliveryManagerID  
   INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TRP.RequirementID  
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID  
   AND CAST(TRP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
         AND StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
   WHERE (SDM.RoleID IN (11,12,28) OR SDM.UserID=55)  
   AND SDM.ISActive=1  
   AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
   GROUP BY SDM.DisplayUserName,SDM.UserID  
),  
  
S AS (  
 SELECT   
  CASE WHEN SDM.UserID=55 THEN 'No Assign' ELSE SDM.DisplayUserName END as ServiceDeleiveryManager,  
  TotalDeclined=SUM(CASE WHEN StatusName='Declined' THEN 1 ELSE 0 END),  
  TotalCancelled=SUM(CASE WHEN StatusName='Cancelled' THEN 1 ELSE 0 END),  
  TotalPipeline=SUM(CASE WHEN StatusName='Pipelined' THEN 1 ELSE 0 END),  
  TotalOnHoldSpotlight=SUM(CASE WHEN StatusName='TotalOnHoldSpotlight' THEN 1 ELSE 0 END)  
  FROM UserMaster SDM  WITH(NOLOCK)  
  LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON SDM.UserID=TRP.ServiceDeliveryManagerID  
  AND CAST(TRP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
  INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TRP.RequirementID  
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID  
  WHERE (SDM.RoleID IN (11,12,28) OR SDM.UserID=55)--Account Manager,Sr. Account Manager,Associate Account Manager  
  AND SDM.ISActive=1  
  AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
  GROUP BY SDM.DisplayUserName,SDM.UserID  
 ),  
  
T  AS (  
 SELECT   
   CASE WHEN SDM.UserID=55 THEN 'No Assign' ELSE SDM.DisplayUserName END as ServiceDeleiveryManager,  
   Count(0) as Submissions  
   ,SUM(CASE WHEN VS.SubmissionID > 0 THEN 1 ELSE 0 END) as SubmissionsOverall       
         
  FROM UserMaster SDM  WITH(NOLOCK)  
  LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON SDM.UserID=TRP.ServiceDeliveryManagerID  
    AND TRP.StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
  RIGHT JOIN VW_Submission VS WITH(NOLOCK) ON TRP.RequirementID=VS.RequirementID  
  INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = VS.ClientID  
  WHERE (SDM.RoleID IN (11,12,28) OR SDM.UserID=55)  
  AND SDM.ISActive=1  
  AND VS.SubmissionStatus =2  
  AND CAST(VS.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
  AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
  GROUP BY SDM.DisplayUserName,SDM.UserID  
)  
  
  
 SELECT   
  A.ServiceDeleiveryManager,  
  Requirement,  
  Answered,  
  ResponseRate=STR(CASE WHEN ISNULL(Requirement,0)=0 THEN 0 ELSE (Answered*100) /  CASE WHEN Requirement is null OR Requirement = 0 then 1 else Requirement END  END ) +'%',  
  Positions,  
  Submission as 'Submission Today',  
  ISNULL(SubmissionsOverall,0)SubmissionsOverall,  
  TotalDeclined,  
  TotalCancelled,  
  TotalPipeline,  
  TotalOnHoldSpotlight  
 FROM A WITH(NOLOCK)  
 LEFT JOIN S WITH(NOLOCK) ON A.ServiceDeleiveryManager=S.ServiceDeleiveryManager  
 LEFT JOIN T  WITH(NOLOCK) ON  T.ServiceDeleiveryManager=A.ServiceDeleiveryManager   
  AND T.ServiceDeleiveryManager=S.ServiceDeleiveryManager  
 ORder by A.ServiceDeleiveryManager  
       
  
    --end of service deleivery manager   
    --Account Manager  
    ;WITH A AS (  
  
  SELECT   
   CASE WHEN AM.UserID=55 THEN 'No Assign' ELSE AM.DisplayUserName END as AccountManager,  
   Count(0) as Requirement,  
   Answered=SUM (CASE WHEN ISNULL(TRP.Submission,0) > 0 THEN 1 ELSE 0 END),  
   Positions=SUM(ISNULL(TRP.PositionsOpened,0)),   
   Submission=SUM (CASE WHEN TRP.Submission > 0 THEN TRP.Submission ELSE 0 END)  
  
   FROM UserMaster AM  WITH(NOLOCK)  
   LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON AM.UserID=TRP.AccountManagerID  
   INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TRP.RequirementID  
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID  
   AND CAST(TRP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
         AND StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
   WHERE (AM.RoleID IN(2,33,34,21,29) OR AM.UserID=55)--Account Manager,Sr. Account Manager,Associate Account Manager  
   AND AM.ISActive=1  
   AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
   GROUP BY AM.DisplayUserName,AM.UserID  
),  
  
S AS (  
 SELECT CASE WHEN AM.UserID=55 THEN 'No Assign' ELSE AM.DisplayUserName END as AccountManager,  
  TotalDeclined=SUM(CASE WHEN StatusName='Declined' THEN 1 ELSE 0 END),  
  TotalCancelled=SUM(CASE WHEN StatusName='Cancelled' THEN 1 ELSE 0 END),  
  TotalPipeline=SUM(CASE WHEN StatusName='Pipelined' THEN 1 ELSE 0 END),  
  TotalOnHoldSpotlight=SUM(CASE WHEN StatusName='TotalOnHoldSpotlight' THEN 1 ELSE 0 END)  
  FROM UserMaster AM  WITH(NOLOCK)  
  LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON AM.UserID=TRP.AccountManagerID  
  AND CAST(TRP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
  INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = TRP.RequirementID  
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID  
  WHERE (AM.RoleID IN(2,33,34,21,29) OR AM.UserID=55)--Account Manager,Sr. Account Manager,Associate Account Manager  
  AND AM.ISActive=1  
  AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
  GROUP BY AM.DisplayUserName,AM.UserID  
 ),  
  
T  AS (  
 SELECT   
   CASE WHEN AM.UserID=55 THEN 'No Assign' ELSE AM.DisplayUserName END as AccountManager,  
   Count(0) as Submissions  
   ,SUM(CASE WHEN VS.SubmissionID > 0 THEN 1 ELSE 0 END) as SubmissionsOverall       
         
  FROM UserMaster AM  WITH(NOLOCK)  
  LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON AM.UserID=TRP.AccountManagerID  
    AND TRP.StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
  RIGHT JOIN VW_Submission VS WITH(NOLOCK) ON TRP.RequirementID=VS.RequirementID  
  INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = VS.ClientID  
  WHERE (AM.RoleID IN(2,33,34,21,29) OR AM.UserID=55)--Account Manager,Sr. Account Manager,Associate Account Manager  
  AND AM.ISActive=1  
  AND VS.SubmissionStatus =2  
  AND CAST(VS.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
  AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
  GROUP BY AM.DisplayUserName,AM.UserID  
)  
  
  
 SELECT   
  A.AccountManager,  
  Requirement,  
  Answered,  
  ResponseRate=STR(CASE WHEN ISNULL(Requirement,0)=0 THEN 0 ELSE (Answered*100) /  CASE WHEN Requirement is null OR Requirement = 0 then 1 else Requirement END  END ) +'%',  
  Positions,  
  Submission,  
  ISNULL(SubmissionsOverall,0)SubmissionsOverall,  
  TotalDeclined,  
  TotalCancelled,  
  TotalPipeline,  
  TotalOnHoldSpotlight  
 FROM A WITH(NOLOCK)  
 LEFT JOIN S WITH(NOLOCK) ON A.AccountManager=S.AccountManager  
 LEFT JOIN T  WITH(NOLOCK) ON  T.AccountManager=A.AccountManager AND T.AccountManager=S.AccountManager  
 ORder by A.AccountManager  
    --end of Account Manager  
  
    --client wise Summary  
;WITH A AS (  
  
  SELECT   
   CM.ClientName,  
   Count(TRP.RequirementID) as Requirement,  
   Answered=SUM (CASE WHEN ISNULL(TRP.Submission,0) > 0 THEN 1 ELSE 0 END),  
   Positions=SUM(ISNULL(PositionsOpened,0)),   
   Submission=SUM (CASE WHEN TRP.Submission > 0 THEN TRP.Submission ELSE 0 END)  
  
   FROM ClientMaster CM  WITH(NOLOCK)  
   LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON CM.ClientName=TRP.ClientName  
    AND CAST(TRP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
         AND StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
   WHERE CM.ISActive=1   
   AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
   GROUP BY CM.ClientName  
),  
  
S AS (  
 SELECT   
  CM.ClientName,  
  TotalDeclined=SUM(CASE WHEN StatusName='Declined' THEN 1 ELSE 0 END),  
  TotalCancelled=SUM(CASE WHEN StatusName='Cancelled' THEN 1 ELSE 0 END),  
  TotalPipeline=SUM(CASE WHEN StatusName='Pipelined' THEN 1 ELSE 0 END),  
  TotalOnHoldSpotlight=SUM(CASE WHEN StatusName='TotalOnHoldSpotlight' THEN 1 ELSE 0 END)  
  FROM ClientMaster CM  WITH(NOLOCK)  
  LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON CM.ClientName=TRP.ClientName  
   AND CAST(TRP.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
  WHERE CM.ISActive=1   
  AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
  GROUP BY CM.ClientName  
 ),  
  
T  AS (  
 SELECT   
   CM.ClientName,  
   Count(0) as Submissions  
   ,SUM(CASE WHEN VS.SubmissionID > 0 THEN 1 ELSE 0 END) as SubmissionsOverall       
         
  FROM ClientMaster CM  WITH(NOLOCK)  
  LEFT JOIN TempRequirementPerformance TRP WITH(NOLOCK) ON CM.ClientName=TRP.ClientName  
    AND TRP.StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call','Client Pre ID Req','Do Not Work')   
  RIGHT JOIN VW_Submission VS WITH(NOLOCK) ON TRP.RequirementID=VS.RequirementID  
  WHERE CM.ISActive=1  
  AND VS.SubmissionStatus =2  
  AND CAST(VS.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
  AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)  
  GROUP BY CM.ClientName  
)  
  
  
 SELECT   
  A.ClientName,  
  Requirement,  
  Answered,  
  ResponseRate= STR(CASE WHEN ISNULL(Requirement,0)=0 THEN 0 ELSE (Answered*100) /  CASE WHEN Requirement is null OR Requirement = 0 then 1 else Requirement END  END ) +'%',   
      
  Positions,  
  Submission as 'Submission Today',  
  ISNULL(SubmissionsOverall,0)SubmissionsOverall,  
  TotalDeclined,  
  TotalCancelled,  
  TotalPipeline,  
  TotalOnHoldSpotlight  
 FROM A WITH(NOLOCK)  
 LEFT JOIN S WITH(NOLOCK) ON A.ClientName=S.ClientName  
 LEFT JOIN T  WITH(NOLOCK) ON  T.ClientName=A.ClientName   
  AND T.ClientName=S.ClientName  
 ORder by A.ClientName  
    --end of Client Wise Summary  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             IF(@@ERROR <> 0)  
                 BEGIN  
                     EXEC uspErrorHandling;  
                 END;  
         END CATCH;  
     END;

GO

