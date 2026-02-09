CREATE PROCEDURE [Beta_usp_Report_WeeklyBillRate]  
-- --=============================================  
-- --Author  : Haresh Kyada  
-- --Create date : 28-04-2020  
-- --Description : Get Summary of Hired Candidate Weekly BillRate.  
-- --Parameters : Exec USP_HiredCandidateWeeklyBillRateSummary NULL, '2016-07-04', '2016-09-30',0  
-- --Exec Beta_usp_Report_WeeklyBillRate NULL, '2016-07-04', '2016-09-30',1  
  
----Changed History --=================================================  
/*  
SrNo  Date   Changed by     Purpose                    Requested By  
1   12 May 2022  Sweta rana     The sequesnce of week displayed wrong in the report issue reported by sneha   Sneha  
2   09 jun 2022  Sandip Patel    EmploymentProjectStatusMasterID IN (1,10,11)          Nish Sir  
                Not required for getting active hired based on given date period.  
*/  
---- --=============================================
--declare
@ClientIDs VARCHAR(2000)=NULL  
,@StartDate DATETIME = NULL--'2016-07-04'  
,@EndDate DATETIME =  NULL--'2016-09-30'  
,@CompanyID TINYINT=0  
AS  
BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
     
   DECLARE @IsClient INT=0  
   IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')  
    BEGIN  
     SET @IsClient = 1;  
    END  
   IF OBJECT_ID('tempdb..#ConsWork') IS NOT NULL  
               BEGIN  
     DROP TABLE #ConsWork  
               END   
   IF OBJECT_ID('tempdb..#TempCols') IS NOT NULL  
               BEGIN  
                    DROP TABLE #TempCols  
               END   
   IF OBJECT_ID('tempdb..#WeekDetail') IS NOT NULL  
               BEGIN  
                    DROP TABLE #WeekDetail  
               END   
  
     
   CREATE TABLE #ConsWork( ID INT IDENTITY(1,1),  
    CandidateID INT,  
    Candidatename VARCHAR(250),  
    ClientName VARCHAR(250),  
    BillRate DECIMAL(10,2),  
    EmploymentProjectStatusText VARCHAR(150),  
    EmpStartDate DATETIME,  
    EmpEndDate DATETIME,  
    ContractType VARCHAR(250)  
                )                    
  
    INSERT INTO #ConsWork(CandidateID,  
    Candidatename,  
    ClientName,  
    BillRate,  
    EmploymentProjectStatusText,  
    EmpStartDate,  
    EmpEndDate,  
    ContractType)  
   SELECT CM.CandidateID  
    ,CandidateName=ISNULL(CM.LastName,'') + ' ' + ISNULL(CM.FirstName,'')  
    ,CLM.ClientName  
             ,E.BillRate   
    ,EPSM.EmploymentProjectStatusText AS EmploymentProjectStatusText  
    ,CONVERT(VARCHAR,E.EmploymentStartDate,101)  
    ,CONVERT(VARCHAR,ISNULL(EE.EmploymentExpectedEndDate,oam.OfferAcceptedEndDate),101)    
    ,CTM.ContractTypeText as ContractType                                                             
            FROM Selection S WITH (NOLOCK)  
            INNER JOIN MultipleSelection MS WITH (NOLOCK)   
    ON MS.SelectionID = S.SelectionID  
            INNER JOIN SingleSelection SS WITH(NOLOCK)       
    ON SS.SelectionID = MS.SelectionID  
            INNER JOIN CandidateMaster AS CM WITH (NOLOCK)   
    ON CM.CandidateID = S.CandidateID  
            INNER JOIN RequirementMaster RM WITH (NOLOCK)       
    ON RM.RequirementID = S.RequirementID  
            LEFT JOIN ClientMaster CLM WITH (NOLOCK)      
    ON CLM.ClientID = RM.ClientID  
            LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK)   
    ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
            LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)   
    ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
            LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)   
    ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
            LEFT OUTER JOIN EmploymentMaster EM WITH (NOLOCK)      
    ON EM.EmploymentMasterID = EOATXN.EmploymentMasterID  
            LEFT OUTER JOIN Employment AS E WITH (NOLOCK)   
    ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
   LEFT
 JOIN ContractTypeMaster  AS CTM WITH (NOLOCK)   
    ON OAM.ContractTypeID=CTM.ContractTypeID  
            LEFT OUTER JOIN  
                ( SELECT EmploymentOATXNID  
     ,EmploymentExpectedEndDate  
     ,ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC)destrank  
                   FROM EmploymentEnd) EE            
     ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1  
            LEFT OUTER JOIN EmploymentProjectStatusDetail EPST WITH (NOLOCK)   
    ON EPST.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
            LEFT OUTER JOIN QuickBookEmployeeMaster AS QBEM WITH (NOLOCK)   
    ON (QBEM.QB_Employee_Id = EM.QB_Employee_Id)  
            LEFT OUTER JOIN EmploymentProjectStatusMaster AS EPSM   
    ON EPST.EmploymentProjectStatusMasterID=EPSM.EmploymentProjectStatusMasterID --       Left outer join dbo.EmploymentEnd as EE on EE.EmploymentOATXNID =  EOATXN.OfferAcceptedTXNID  
              
            WHERE ((@IsClient=0 AND 1 = 1)   
     OR (@IsClient = 1 AND RM.ClientID IN ( SELECT data FROM DBO.Split(@ClientIDs, ','))))  
   AND ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate)>=@StartDate   
            AND E.EmploymentStartDate <= @EndDate  
            AND RM.ClientID <> 110   
            AND CLM.ClientAccountTypeID IN (1)  
   AND OAM.HiringStatusID = 2  
            AND MS.ActionTaken=7  
            AND SS.ActionID = 7   
            AND S.CompanyID=@CompanyID  
   ----AND EPST.EmploymentProjectStatusMasterID IN (1,10,11) Not required for getting active hired based on given date period.  
  
   --Added Dyear -- Sweta -- 12 may 2022  
    CREATE TABLE #WeekDetail (StartDate DATETIME,  
    EndDate DATETIME,  
    WeekNo INT,  
    WeekName VARCHAR(50),
	CandidateID int,
    ClientName VARCHAR(250),  
    Candidatename VARCHAR(250),  
    EmpStartDate DATETIME,  
    EmpEndDate DATETIME,  
    BillRate DECIMAL(10,2),  
    EmploymentProjectStatusText VARCHAR(150),  
    RNO INT,  
    ContractType VARCHAR(250),  
    DYear INT  
   )  
  
   ;WITH CTE AS (SELECT   
    DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, @StartDate)), -1) AS StartDate,  
    DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, @StartDate)), 5) AS EndDate  
    FROM (SELECT DISTINCT number FROM MASTER.dbo.spt_values  
      WHERE name IS NULL) n  
    WHERE DATEADD(wk, number, @StartDate) <= @Enddate)  
     
   INSERT INTO #WeekDetail  
   SELECT StartDate,  
    EndDate,  
    CAST(LTRIM(STR(CASE WHEN 7-DATEPART(dw,DATEADD(dd,1,DATEADD(yy,DATEDIFF(yy,0,StartDate)-1,0))) < 2   
     THEN DATEPART(wk,StartDate)-1 ELSE DATEPART(wk,StartDate) END)) AS INT) AS WeekNo,  
     LTRIM(STR(Year(StartDate))) +'-'+   
     UPPER(CAST(DATENAME(mm,StartDate) AS VARCHAR(3))) +'-'+   LTRIM(STR(  
     CASE WHEN 7-DATEPART(dw,DATEADD(dd,1,DATEADD(yy,DATEDIFF(yy,0,StartDate)-1,0))) < 2   
     THEN DATEPART(wk,StartDate)-1 ELSE DATEPART(wk,StartDate) END)) AS WeekName,  
	CandidateID,
    ClientName,  
    Candidatename,   
    cw.EmpStartdate,  
    cw.EmpEnddate,  
    BillRate,       
    EmploymentProjectStatusText,   
    RNo = ROW_NUMBER() OVER(ORDER BY StartDate),  
    ContractType,  
    DYear=DATEPART(Year,StartDate)--Added Dyear -- Sweta -- 12 may 2022  
   FROM #ConsWork cw INNER JOIN CTE TT   
    ON cw.EmpEndDate >= TT.StartDate AND cw.EmpStartDate <= TT.EndDate  
    WHERE ContractType <> 'Direct Hire' -- Added By Sweta & sandip Bhai  
  
   -- -- Added By Sweta & sandip Bhai -- Start  
   -- UNION  ALL  
  
  
   --SELECT StartDate,  
   -- EndDate,  
   -- CAST(LTRIM(STR(CASE WHEN 7-DATEPART(dw,DATEADD(dd,1,DATEADD(yy,DATEDIFF(yy,0,StartDate)-1,0))) < 2   
   --  THEN DATEPART(wk,StartDate)-1 ELSE DATEPART(wk,StartDate) END)) AS INT) AS WeekNo,  
   --  LTRIM(STR(Year(StartDate))) +'-'+   
   --  UPPER(CAST(DATENAME(mm,StartDate) AS VARCHAR(3))) +'-'+   LTRIM(STR(  
   --  CASE WHEN 7-DATEPART(dw,DATEADD(dd,1,DATEADD(yy,DATEDIFF(yy,0,StartDate)-1,0))) < 2   
   --  THEN DATEPART(wk,StartDate)-1 ELSE DATEPART(wk,StartDate) END)) AS WeekName,  
   -- ClientName,  
   -- Candidatename,   
   -- cw.EmpStartdate,  
   -- cw.EmpEnddate,  
   -- BillRate,       
   -- EmploymentProjectStatusText,   
   -- RNo = ROW_NUMBER() OVER(ORDER BY StartDate),  
   -- ContractType,  
   -- DYear=DATEPART(Year,StartDate)--Added Dyear -- Sweta -- 12 may 2022  
   --FROM #ConsWork cw INNER JOIN CTE TT   
   -- ON cw.EmpStartDate BETWEEN TT.StartDate AND TT.EndDate      
   -- WHERE ContractType = 'Direct Hire'   
  
   --  ---- Added By Sweta & sandip Bhai -- END  
  
   ;WITH ss AS(SELECT ROW_NUMBER()OVER(PARTITION BY WeekName ORDER  BY RNo) RN, WeekNo, WeekName, RNO,DYear FROM  #WeekDetail)   
    SELECT WeekNo, WeekName, RN, RNo,DYear--Added Dyear -- Sweta -- 12 may 2022  
    INTO #TempCols   
    FROM SS WHERE SS.RN = 1 ORDER BY RNo  
  
   DECLARE @SQLEXEC VARCHAR(MAX) = NULL, @Cols VARCHAR(MAX) = NULL,  @SumCols VARCHAR(MAX) = NULL  
    SELECT @Cols = COALESCE(@COLS + ', ','') + QUOTENAME(WeekName) FROM   
    (  
     SELECT WeekNo, WeekName, RNo,DYear FROM  #TempCols   
    )AS B  ORDER BY DYear,WeekNo,RNo -- order by Year-- Sweta -- 12 may 2022  
  
   SET @SQLEXEC = 'Select CandidateID, ClientName as Client, Candidatename as Consultants, EmploymentProjectStatusText as [Project Status], ContractType as [Contract Type], convert(varchar(15), EmpStartdate ,101) as [Start Date],  convert(varchar(15), EmpEndDate ,101)
  as [End Date], '+  @Cols  +' From   
    (Select  CandidateID,ClientName, Candidatename, EmpStartdate, EmpEnddate, BillRate, WeekName, EmploymentProjectStatusText,ContractType  
     FROM #WeekDetail )src   
    PIVOT(MAX(BillRate) For WeekName IN ('+ @Cols +')) as xx  
    Group by CandidateID,ClientName,Candidatename, EmploymentProjectStatusText,ContractType, EmpStartdate, EmpEndDate, '+ @Cols +''        
   
    EXEC (@SQLEXEC)  
    
  SET NOCOUNT OFF;   
   
   END TRY  
         BEGIN CATCH  
   EXEC dbo.Usperrorhandling;  
         END CATCH;  
END;

GO

