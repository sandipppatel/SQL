  
CREATE PROCEDURE [Usp_SC_Report_CadidateIntakeData]             
-- =============================================            
-- Author:  Jaimin Patel            
-- Create date: 12/05/2024            
-- Description: To display report for candidates Intake data            
-- EXEC Usp_SC_Report_CadidateIntakeData 0, 0, '2025-01-01', '2025-12-31', 0,1,0,null,0        
-- =============================================            
 -- Add the parameters for the stored procedure here         
--declare        
@PageNo                  INT   = 1,            
@PageSize                INT   = 20,        
@StartDate     DATETIME  = null, --'2025-03-10',--'2023-01-01',        
@EndDate     DATETIME  =  null, --  '2025-03-10',--'2023-04-30',        
@CountryID     INT   = 1,          
@CompanyID        INT   = 1,          
@CandidateAttempt   INT   = 0,            
@SelectedUser            NVARCHAR(200) = null,            
@ProviderID     INT   = 0            
AS            
BEGIN            
 -- SET NOCOUNT ON added to prevent extra result sets from        
 -- interfering with SELECT statements.            
 SET NOCOUNT ON;            
            
  BEGIN TRY            
    -- Insert statements for procedure here            
   IF (@SelectedUser = '')            
   BEGIN            
    SET @SelectedUser = NULL;            
   END            
            
 IF @ProviderID is null      
 BEGIN      
  SET @ProviderID = 0      
 END      
      
            DECLARE @RID INT= 0, @CompID INT= 0;   
   DECLARE @FirstRec INT;     
     
   IF(@PageSize = 0)        
     BEGIN          
      SELECT @PageSize = COUNT(0)           
      FROM CandidateIntakeTxn WITH(NOLOCK)          
     END     
            
     SET @FirstRec = CASE WHEN @PageNo <= 1 THEN 0                           
    ELSE (@PageNo - 1) * @PageSize                           
   END;     
                    
                      
            DECLARE @IsVeteran BIT= 0, @IsSDate BIT= 1, @IsRCI BIT= 0;           
                        
 --------------------------Start Search ------------------------------------            
----------------- Search by Provider ------------------------------------        
      IF Object_ID('TEMPDB..#FinalCandidateList') IS NOT NULL            
        BEGIN            
            DROP TABLE #FinalCandidateList;            
        END        
   IF Object_ID('TEMPDB..#FinalCandidates') IS NOT NULL            
        BEGIN            
            DROP TABLE #FinalCandidates;            
        END            
       
  CREATE TABLE #FinalCandidateList (CandidateID INT, NoResponse bit,  SR INT IDENTITY (1,1) primary key)            
  CREATE TABLE #FinalCandidates (CandidateID INT , ID INT IDENTITY (1,1) primary key)            
        
   CREATE NONCLUSTERED INDEX IXFinalCandidateList_CandidateID ON  #FinalCandidateList ([CandidateID])      
   CREATE NONCLUSTERED INDEX IXFinalCandidates_1213 ON  #FinalCandidates ([CandidateID])      
      
      
      
      
      
            DECLARE @cnt INT  = 1            
            DECLARE @CndIDs TABLE(CandidateID INT, ID INT);        
       
           
      
    
       
         
            INSERT INTO #FinalCandidateList(CandidateID,NoResponse)         
            SELECT cm.CandidateID,CIT.NoResponse        
            FROM [dbo].CandidateMaster CM WITH (NOLOCK)        
     LEFT JOIN CandidateIntakeTxn CIT WITH (NOLOCK) ON CIT.CandidateID = cm.CandidateID         
            WHERE  CM.CompanyID = @CompanyID --AND (CIT.NoResponse IS NULL OR CIT.NoResponse = 0)   
     AND ((@CountryID > 0 AND CM.CountryID = @CountryId ) OR (@CountryID = 0 AND 1=1))        
     AND (( NOT EXISTS (            
       SELECT 1            
       FROM vw_Hired hc WITH (NOLOCK)            
       INNER JOIN Selection S WITH(NOLOCK) ON hc.Requirementid=S.Requirementid AND S.CompanyID = @CompanyID            
       WHERE hc.CandidateID = CM.CandidateID  And EmploymentProjectStatusMasterID IN(1,9,11) AND ActionTaken=7)            
        AND NOT EXISTS ( -- hide direct hired or convert to perm candidates             
      SELECT CandidateID            
      FROM vw_SC_DirectHiredOrConvertToPermCandidateList a  WITH (NOLOCK)             
      WHERE a.CandidateID = CM.CandidateID)      
      )      
        )        
      AND ((NOT EXISTS (            
      SELECT 1            
       FROM vw_FlagCandidateList a1  WITH (NOLOCK)             
          WHERE a1.CandidateID = CM.CandidateID)))        
     AND ( NOT EXISTS (            
      SELECT 1            
      FROM dbo.[vw_SC_NotSpecialNeedsCandidates] ctt WITH (NOLOCK)            
      WHERE Ctt.CandidateId = CM.CandidateID)            
       )        
               
     AND ((@ProviderID > 0       
      AND EXISTS(Select 1 from SupportProviderCandidateConnection CCM WITH(NOLOCK) WHERE CCM.CandidateID = CM.CandidateID       
      AND CCM.StatusID = 2 AND CCM.IsActive = 1 AND CCM.supportproviderid = @ProviderID )) OR (@ProviderID = 0 AND 1=1))        
     AND (((@CandidateAttempt = 0 OR @CandidateAttempt is null) and   
      (CAST(ProfileUpdatedOn AS DATE) between CAST(@StartDate AS DATE)            
        AND   CAST(@EndDate AS DATE))  
       ) OR ((@CandidateAttempt >0 and 1 = 1)))  
     OPTION (RECOMPILE);                  
                 
   
   
  
  
     INSERT INTO #FinalCandidates (CandidateID)  
  SELECT CandidateID from #FinalCandidateList  
   
 --SELECT * from #FinalCandidates  
 ---------------------------------------------------------------------------------------             
        
   IF(@CandidateAttempt > 0)            
   BEGIN        
      
      
    --Print '(@CandidateAttempt > 0)      '       
      
    DECLARE @countUser INT = 0;            
    SELECT @countUser = count(1) FROM dbo.Split(@SelectedUser,',')        
      
    IF(@CandidateAttempt = 1)            
    BEGIN         
      
 SET @cnt = @cnt + 1  
   Insert into #FinalCandidates(CandidateID)  
   SELECT CIt.CandidateID          
      FROM CandidateIntakeTxn CIT WITH(NOLOCK)            
      WHERE FirtsAttemptDate IS NOT NULL          
      AND ((@countUser = 0  AND 1=1) OR             
    (@countUser > 0 AND  EXISTS (SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE FirstAttemptBy = Data )))            
      AND ((@StartDate IS NOT NULL           
    AND (CAST(FirtsAttemptDate AS DATE) between CAST(@StartDate AS DATE)            
    AND   CAST(@EndDate AS DATE)))         
    OR (@StartDate IS NULL AND 1 = 1))      
   AND EXISTS(Select 1 from #FinalCandidateList b  Where CIT.CandidateID = b.CandidateID AND (b.NoResponse IS NULL OR b.NoResponse = 0) )      
      
      
      
      
    END            
    ELSE IF(@CandidateAttempt = 2)            
    BEGIN       
 SET @cnt = @cnt + 1  
  Insert into #FinalCandidates(CandidateID)      
  SELECT CIt.CandidateID            
     FROM CandidateIntakeTxn CIT WITH(NOLOCK)            
     WHERE SecondAttemptDate IS NOT NULL          
     AND ((@countUser = 0  AND 1=1) OR             
   (@countUser > 0 AND  EXISTS (SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE SecondAttemptBy = Data )))            
     AND ((@StartDate IS NOT NULL           
   AND (CAST(SecondAttemptDate AS DATE) between CAST(@StartDate AS DATE)            
      AND   CAST(@EndDate AS DATE)))         
   OR (@StartDate IS NULL AND 1 = 1))      
     AND EXISTS(Select 1 from #FinalCandidateList b  Where CIT.CandidateID = b.CandidateID  AND (b.NoResponse IS NULL OR b.NoResponse = 0) )      
      
      
            
      
    END            
    ELSE IF(@CandidateAttempt = 3)            
    BEGIN          
 SET @cnt = @cnt + 1  
  Insert into #FinalCandidates(CandidateID)      
  SELECT CIT.CandidateID            
     FROM CandidateIntakeTxn CIT WITH(NOLOCK)            
     WHERE ThirdAttemptDate IS NOT NULL          
     AND ((@countUser = 0  AND 1=1) OR             
   (@countUser > 0 AND  EXISTS (SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE ThirdAttemptBy = Data )))            
     AND ((@StartDate IS NOT NULL           
   AND (CAST(ThirdAttemptDate AS DATE) between CAST(@StartDate AS DATE)            
      AND   CAST(@EndDate AS DATE)))         
   OR (@StartDate IS NULL AND 1 = 1))      
     AND EXISTS(Select 1 from #FinalCandidateList b  Where CIT.CandidateID = b.CandidateID  AND (b.NoResponse IS NULL OR b.NoResponse = 0) )      
      
      
            
              
    END            
    ELSE IF(@CandidateAttempt = 4)            
    BEGIN        
 SET @cnt = @cnt + 1  
  Insert into #FinalCandidates(CandidateID)      
  SELECT CIT.CandidateID            
     FROM CandidateIntakeTxn CIT WITH(NOLOCK)            
     WHERE  NoResponse = 1            
     AND ((@countUser = 0  AND 1=1) OR             
   (@countUser > 0 AND  EXISTS (SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE NoResponseBy = Data )))            
     AND ((@StartDate IS NOT NULL           
   AND (CAST(NoResponseDate AS DATE) between CAST(@StartDate AS DATE)            
      AND   CAST(@EndDate AS DATE)))         
   OR (@StartDate IS NULL AND 1 = 1))      
     AND EXISTS(Select 1 from #FinalCandidateList b  Where CIT.CandidateID = b.CandidateID)      
       
            
            
    END            
    ELSE IF(@CandidateAttempt = 5)            
    BEGIN            
 SET @cnt = @cnt + 1  
  Insert into #FinalCandidates(CandidateID)      
  SELECT CIT.CandidateID            
     FROM CandidateIntakeTxn CIT WITH(NOLOCK)            
     WHERE (IsIntakeCompleted = 1)               
     AND ((@countUser = 0  AND 1=1) OR             
   (@countUser > 0 AND (      
        FirtsAttemptDate IS NULL AND EXISTS (SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE CreatedBy = Data )      
       OR FirtsAttemptDate IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE ModifiedBy = Data  )      
        )))            
     AND ((@StartDate IS NOT NULL           
   AND (CAST(IntakeDate AS DATE) between CAST(@StartDate AS DATE)            
      AND   CAST(@EndDate AS DATE)))         
   OR (@StartDate IS NULL AND 1 = 1))      
     AND EXISTS(Select 1 from #FinalCandidateList b  Where CIT.CandidateID = b.CandidateID  AND (b.NoResponse IS NULL OR b.NoResponse = 0) )      
       
            
            
            
    END                
   END            
   ELSE            
   BEGIN     
     
  --  Print 'gassffagdfgdfagdfagfdgadfgasdasd'      
 --SET @cnt = @cnt + 1  
 --Insert into #FinalCandidates(CandidateID)      
 --Select b.CandidateID      
 --    FROM #FinalCandidateList b WITH(NOLOCK)           
 -- LEFT JOIN CandidateIntakeTxn CIT WITH(NOLOCK)            
 --       ON  CIT.CandidateID = b.CandidateID AND (b.NoResponse IS NULL OR b.NoResponse = 0)      
      
 --Select @cnt as cnt, 'sssss' smg      
 --Select   b.CandidateID      
 --    FROM #FinalCandidateList b            
 --    WHERE NOT EXISTS (SELECT 1           
 --      FROM CandidateIntakeTxn  CIT WITH(NOLOCK)            
 --      WHERE NoResponse = 1 and CIT.CandidateID = b.CandidateID )        
      
       
        
      
    IF(@StartDate IS NOT NULL AND @EndDate IS NOT NULL)            
    BEGIN            
 -- Print '@StartDate IS NOT NULL AND @EndDate IS NOT NULL'      
  SET @cnt = @cnt + 1  
    Insert into #FinalCandidates(CandidateID)      
    Select b.CandidateID       
    FROM #FinalCandidateList b   
    WHERE NOT EXISTS(Select 1 from  
    CandidateIntakeTxn CI WITH(NOLOCK)       
    where b.CandidateID = cI.CandidateID   
  and  ((CAST(FirtsAttemptDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))            
      OR (CAST(SecondAttemptDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) )            
      OR (CAST(ThirdAttemptDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))  
      OR (CAST(IntakeDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))  
      ))       
  
 --Select @cnt as cnt      
    
      
          
    END             
            
    IF ( @SelectedUser IS NOT NULL)            
    BEGIN            
           
 SET @cnt = @cnt + 1  
   Insert into #FinalCandidates(CandidateID)      
  Select b.CandidateID       
    FROM #FinalCandidateList b       
    LEFT JOIN CandidateIntakeTxn CI WITH(NOLOCK)       
    ON b.CandidateID = cI.CandidateID AND (b.NoResponse IS NULL OR b.NoResponse = 0)       
   WHERE EXISTS ( SELECT 1 FROM dbo.Split(@SelectedUser,',') where data in (FirstAttemptBy, SecondAttemptBy, ThirdAttemptBy))      
 --Select @cnt as cnt      
 END      
          
            
   END        
        
    IF Object_ID('TEMPDB..#FinalCandidatesList') IS NOT NULL  
        BEGIN  
            DROP TABLE #FinalCandidatesList;  
        END  
 CREATE TABLE #FinalCandidatesList (CandidateID INT, TotalCNT INT, SR INT IDENTITY (1,1))  
   
 --Select *, @cnt    FROM #FinalCandidates tt  
  
 --SELECT ROW_NUMBER() OVER(PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN,   
 --           tt.CandidateID   
 --       FROM #FinalCandidates tt  
  
  
    ;WITH CandidateIDs AS (  
        SELECT ROW_NUMBER() OVER(PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN,   
            tt.CandidateID   
        FROM #FinalCandidates tt  
    )   
       INSERT INTO #FinalCandidatesList(CandidateID, TotalCNT)  
       SELECT ttt.CandidateID,   
            Count(1) OVER()  
        FROM CandidateIDs  ttt   
            INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID  
        WHERE RN = @cnt      
  
   DECLARE @TotalCNT int  = 0        
    SET @TotalCNT = (SELECT COUNT(1) FROM #FinalCandidatesList WITH(NOLOCK))       
       
          
   SELECT                
    @TotalCNT as TotalCount,            
    CM.CandidateID,            
    CM.CompanyID,            
                ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), CM.Email) AS CandidateName,            
    dbo.UDF_SC_GetCandidateSourceName(CM.CandidateID) AS CreatedBy,              
                CM.CandidateAddress,            
                CM.Email,            
    ISNULL(canM.Home,'-') As Home,        
    ISNULL(canM.Mobile,'-') AS Mobile,        
                --CASE WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Home,'-','') ELSE STUFF(REPLACE(CM.Home,'-',''), 1, 6, 'XXX-XXX-') END AS Home,            
                --CASE WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Mobile,'-','') ELSE STUFF(REPLACE(CM.Mobile,'-',''), 1, 6, 'XXX-XXX-') END AS Mobile,            
                canM.CreatedDate,            
                CM.[Address] AS Street,       
                CM.CityID,            
               CM.StateID,            
                CM.CityName,            
                CM.StateName,            
    CIT.FirtsAttemptDate,        
    CIT.SecondAttemptDate,            
    CIT.ThirdAttemptDate,        
    NoResponse = CASE WHEN CIT.NoResponse = 1 OR CIT.IsIntakeCompleted = 1 THEN 1             
      ELSE 0            
      END             
    ,canM.CandidateCode,        
    --dbo.UDF_SC_CheckCompanyRestriction(3,canM.CandidateID, @UserID, NULL)  as RestrictVisibility                  
     ProviderName = (            
      ISNULL((SELECT SPM.SupportProviderName FROM SupportProviderCandidateConnection SPCC WITH(NOLOCK)        
     INNER JOIN SupportProviderMaster SPM WITH(NOLOCK) on SPM.SupportProviderID = SPCC.SupportProviderID        
        WHERE  SPCC.CandidateID = CM.CandidateID AND SPCC.StatusID = 2 AND SPCC.IsActive = 1) , '-')            
     )             
            FROM #FinalCandidatesList TT WITH (NOLOCK)             
                INNER JOIN CandidateMaster canM WITH (NOLOCK) ON canM.CandidateID = TT.CandidateID         
    INNER JOIN vw_SC_CandidateBasicDetail CM WITH (NOLOCK) ON TT.CandidateID = CM.CandidateID            
                LEFT JOIN CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = CM.CompanyID             
    LEFT JOIN CandidateIntakeTxn CIT WITH (NOLOCK) ON CIT.CandidateID = canM.CandidateID                   
    --LEFT JOIN (            
    -- SELECT TT1.CandidateID             
    --                    --,dbo.UDF_SC_GetAccessOfCandidateByUserID(@UserID, TT1.CandidateID) AS IsGetAccessOfCandidateByUserID             
    --                FROM #FinalCandidates as TT1 WITH (NOLOCK)             
    --) AS IsGAC ON IsGAC.CandidateID = CM.CandidateID            
           
      ORDER BY canM.CreatedDate DESC,TT.SR            
      OFFSET @FirstRec ROWS            
     FETCH NEXT @PageSize ROWS ONLY    
                 OPTION (RECOMPILE);                  
            
      
      
   IF Object_ID('TEMPDB..#FinalCandidateList') IS NOT NULL            
        BEGIN            
            DROP TABLE #FinalCandidateList;            
        END        
   IF Object_ID('TEMPDB..#FinalCandidates') IS NOT NULL            
        BEGIN            
            DROP TABLE #FinalCandidates;            
        END        
      
      
      
 END TRY            
    BEGIN CATCH            
  IF(@@ERROR <> 0)            
     EXEC uspErrorHandling;          
        
  IF Object_ID('TEMPDB..#FinalCandidateList') IS NOT NULL            
        BEGIN            
            DROP TABLE #FinalCandidateList;            
        END        
      
  IF Object_ID('TEMPDB..#FinalCandidates') IS NOT NULL            
        BEGIN            
            DROP TABLE #FinalCandidates;            
        END        
    END CATCH;            
            
 SET NOCOUNT OFF;            
END

GO

