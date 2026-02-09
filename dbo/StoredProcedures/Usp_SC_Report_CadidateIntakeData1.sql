     
CREATE PROCEDURE [Usp_SC_Report_CadidateIntakeData1]           
-- =============================================          
-- Author:  Jaimin Patel          
-- Create date: 12/05/2024          
-- Description: To display report for candidates Intake data          
-- EXEC Usp_SC_Report_CadidateIntakeData1 1, 10, '2025-01-01', '2025-12-31', 0,1,0,null,0      
-- =============================================               
--declare      
@PageNo                  INT   = 1,          
@PageSize                INT   = 20,      
@StartDate     DATETIME  = NULL, -- '2024-01-01',--'2023-01-01',      
@EndDate     DATETIME  = NULL, -- '2024-01-31',--'2023-04-30',      
@CountryID  INT   = 1,        
@CompanyID  INT   = 1,        
@CandidateAttempt  INT   = 0,          
@SelectedUser  NVARCHAR(200) = null,          
@ProviderID    INT   = 0                    
AS          
BEGIN                   
	SET NOCOUNT ON;                  
	BEGIN TRY                    
		IF (@SelectedUser = '')          
		BEGIN          
			SET @SelectedUser = NULL;          
		END          
          
		IF @ProviderID is null    
		BEGIN    
			SET @ProviderID = 0    
		END    
    
		DECLARE @RID INT= 0, @CompID INT= 0,@FirstRec INT;                         
		DECLARE @IsVeteran BIT= 0, @IsSDate BIT= 1, @IsRCI BIT= 0;         
                      
  
		IF Object_ID('TEMPDB..#FinalCandidateList') IS NOT NULL          
		BEGIN          
			DROP TABLE #FinalCandidateList;          
		END      
		IF Object_ID('TEMPDB..#FinalCandidates') IS NOT NULL          
		BEGIN          
			DROP TABLE #FinalCandidates;          
		END          
     
		CREATE TABLE #FinalCandidateList (CandidateID INT,  SR INT IDENTITY (1,1) primary key)          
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
             

		IF(@CandidateAttempt > 0)          
		BEGIN         
			DECLARE @countUser INT;

			SELECT @countUser = COUNT(1)  FROM dbo.Split(@SelectedUser, ',');    
    
			IF(@CandidateAttempt = 1)          
			BEGIN           
				INSERT INTO #FinalCandidates(CandidateID)
				SELECT CIT.CandidateID
				FROM CandidateIntakeTxn CIT WITH (NOLOCK)
				WHERE CIT.FirtsAttemptDate IS NOT NULL
				AND (
					@countUser = 0 OR
					EXISTS (
						SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE FirstAttemptBy = Data 
					))
				AND (
					(@StartDate IS NULL) OR
					(CAST(CIT.FirtsAttemptDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))
					)
				AND EXISTS (
					SELECT 1 FROM #FinalCandidateList b WHERE CIT.CandidateID = b.CandidateID
					);  
			END          
			ELSE IF (@CandidateAttempt = 2)
			BEGIN
				INSERT INTO #FinalCandidates(CandidateID)
				SELECT CIT.CandidateID
				FROM CandidateIntakeTxn CIT WITH (NOLOCK)
				WHERE CIT.SecondAttemptDate IS NOT NULL
				AND (
					@countUser = 0 OR
					EXISTS (
						SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE SecondAttemptBy = Data 
					))
				AND (
					(@StartDate IS NULL) OR
					(CAST(CIT.SecondAttemptDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))
				)
				AND EXISTS (
					SELECT 1 FROM #FinalCandidateList b WHERE CIT.CandidateID = b.CandidateID
				);
			END
			ELSE IF (@CandidateAttempt = 3)
			BEGIN
				INSERT INTO #FinalCandidates(CandidateID)
				SELECT CIT.CandidateID
				FROM CandidateIntakeTxn CIT WITH (NOLOCK)
				WHERE CIT.ThirdAttemptDate IS NOT NULL
				AND (
					@countUser = 0 OR
					EXISTS (
						SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE ThirdAttemptBy= Data 
					))
				AND (
					(@StartDate IS NULL) OR
					(CAST(CIT.ThirdAttemptDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))
				)
				AND EXISTS (
					SELECT 1 FROM #FinalCandidateList b WHERE CIT.CandidateID = b.CandidateID);
			END
			ELSE IF (@CandidateAttempt = 4)
			BEGIN
				INSERT INTO #FinalCandidates(CandidateID)
				SELECT CIT.CandidateID
				FROM CandidateIntakeTxn CIT WITH (NOLOCK)
				WHERE CIT.NoResponse = 1
				AND (
					@countUser = 0 OR
					EXISTS (
						SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE NoResponseBy = Data 
					))
				AND (
					(@StartDate IS NULL) OR
					(CAST(CIT.NoResponseDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)))
				AND EXISTS (
					SELECT 1 FROM #FinalCandidateList b WHERE CIT.CandidateID = b.CandidateID);
			END         
			ELSE IF (@CandidateAttempt = 5)
			BEGIN
				INSERT INTO #FinalCandidates(CandidateID)
				SELECT CIT.CandidateID
				FROM CandidateIntakeTxn CIT WITH (NOLOCK)
				WHERE CIT.IsIntakeCompleted = 1
			   AND ((@countUser = 0) OR           
			   (@countUser > 0 AND (    
					FirtsAttemptDate IS NULL AND EXISTS (SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE CreatedBy = Data )    
				   OR FirtsAttemptDate IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Split(@SelectedUser,',') WHERE ModifiedBy = Data  )    
					))) 
				AND (
					(@StartDate IS NULL) OR
					(CAST(CIT.IntakeDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)))
				AND EXISTS (
					SELECT 1 FROM #FinalCandidateList b WHERE CIT.CandidateID = b.CandidateID);
			END
              
		END          
		ELSE          
		BEGIN              
			Insert into #FinalCandidates(CandidateID)    
			Select b.CandidateID    
				FROM #FinalCandidateList b  WITH(NOLOCK)         
			INNER JOIN CandidateIntakeTxn  CIT WITH(NOLOCK)          
				ON CIT.CandidateID = b.CandidateID    
   
		IF(@StartDate IS NOT NULL AND @EndDate IS NOT NULL)          
		BEGIN            
			Insert into #FinalCandidates(CandidateID)    
			Select b.CandidateID     
				FROM #FinalCandidateList b      
			INNER JOIN CandidateIntakeTxn CI WITH(NOLOCK)     
				ON b.CandidateID = cI.CandidateID    
			WHERE ((CAST(FirtsAttemptDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))          
			OR (CAST(SecondAttemptDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) )          
			OR (CAST(ThirdAttemptDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)))               
		END           
          
		IF ( @SelectedUser IS NOT NULL)          
		BEGIN                   
			Insert into #FinalCandidates(CandidateID)    
			Select b.CandidateID     
			FROM #FinalCandidateList b     
			INNER JOIN CandidateIntakeTxn CI WITH(NOLOCK)     
			ON b.CandidateID = cI.CandidateID    
			WHERE EXISTS ( SELECT 1 FROM dbo.Split(@SelectedUser,',')
								where data in (FirstAttemptBy, SecondAttemptBy, ThirdAttemptBy))    
		END         
		END      
            
		DECLARE @TotalCNT int  = 0      
		SET @TotalCNT = (SELECT COUNT(1) FROM #FinalCandidates WITH(NOLOCK))     
     
        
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
			canM.CreatedDate,          
			CM.[Address] AS Street,     
			CM.CityID,                          CM.StateID,          
			CM.CityName,          
			CM.StateName,          
			CIT.FirtsAttemptDate,      
			CIT.SecondAttemptDate,          
			CIT.ThirdAttemptDate,      
			NoResponse = CASE WHEN CIT.NoResponse = 1 OR CIT.IsIntakeCompleted = 1 THEN 1 ELSE 0 END,
			canM.CandidateCode,                     
			ProviderName = (          
			ISNULL((SELECT SPM.SupportProviderName FROM SupportProviderCandidateConnection SPCC WITH(NOLOCK)      
			INNER JOIN SupportProviderMaster SPM WITH(NOLOCK) on SPM.SupportProviderID = SPCC.SupportProviderID      
			WHERE  SPCC.CandidateID = CM.CandidateID AND SPCC.StatusID = 2 AND SPCC.IsActive = 1) , '-')
			)           
			FROM #FinalCandidates TT WITH (NOLOCK)           
			INNER JOIN CandidateMaster canM WITH (NOLOCK) 
				ON canM.CandidateID = TT.CandidateID       
			INNER JOIN vw_SC_CandidateBasicDetail CM WITH (NOLOCK) 
				ON TT.CandidateID = CM.CandidateID          
			LEFT JOIN CompanyMaster Company WITH (NOLOCK) 
				ON Company.CompanyID = CM.CompanyID           
			LEFT JOIN CandidateIntakeTxn CIT WITH (NOLOCK) 
				ON CIT.CandidateID = canM.CandidateID                 
			ORDER BY canM.CreatedDate DESC,TT.ID          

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

