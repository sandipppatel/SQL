/*           
Author       : Final Patel          
Created ON   : 12-01-2026          
Description  : Retrieves candidate details based on CallPurpose For OnBoarding  Candidate Group      
Parameters   : @CallPurpose (INT) - Specifies the unique of CallPurpose        
      @CompanyID (INT)        
               @PageNo (INT) - The page number to retrieve (1-based index)         
               @PageSize (INT) - The number of records per page         
               @TotalCount (INT OUTPUT) - Returns the total number of rows for the query         
               @FilterType (INT) - Filter for DNC and UnSubscribedSMS:         
                   0 = No filter (default), 1 = IsDNC=0, 2 = UnSubscribedSMS=0, 3 = Both IsDNC=0 and UnSubscribedSMS=0   
*/     
  
CREATE PROCEDURE dbo.Beta_usp_CC_Onboarding  
(  
    @CallPurpose INT,  
    @CompanyID INT,  
    @PageNo INT,  
    @PageSize INT,  
    @TotalCount INT OUTPUT,  
    @FilterType INT,  
    @FromDate DATE = NULL,  
    @ToDate DATE = NULL  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    /* -------- Pagination -------- */  
    IF @PageNo < 1 SET @PageNo = 1;  
    IF @PageSize < 1 SET @PageSize = 10;  
  
    DECLARE @Offset INT = (@PageNo - 1) * @PageSize;  
  
    /* -------- Date Normalization -------- */  
    IF @FromDate IS NOT NULL AND @ToDate IS NULL  
        SET @ToDate = CAST(GETDATE() AS DATE);  
  
    IF @FromDate IS NOT NULL AND @ToDate IS NOT NULL  
    BEGIN  
        IF DATEDIFF(DAY, @FromDate, @ToDate) > 365  
            SET @FromDate = DATEADD(DAY, -365, @ToDate);  
    END  
  
    DECLARE @EffectiveFromDate DATETIME =  
        ISNULL(CAST(@FromDate AS DATETIME), DATEADD(YEAR, -1, GETDATE()));  
  
    DECLARE @EffectiveToDate DATETIME =  
        ISNULL(DATEADD(DAY, 1, CAST(@ToDate AS DATETIME)), GETDATE());  
  
    /* -------- Business Logic -------- */  
    -- 1. Background Check Incomplete          
        IF @CallPurpose = '1'          
            BEGIN     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(DISTINCT CM.CandidateID)     
            FROM dbo.Selection S WITH(NOLOCK)     
                INNER JOIN dbo.SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID     
                INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID     
                INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                LEFT JOIN dbo.RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID     
                LEFT JOIN dbo.UserMaster AM WITH(NOLOCK) ON RUT.AccountManager = AM.UserID     
                LEFT JOIN dbo.RequirementRate RR WITH(NOLOCK) ON RM.RequirementID = RR.RequirementID     
                INNER JOIN dbo.PayRateTypeMaster PRTM WITH(NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID     
                INNER JOIN dbo.ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID     
                LEFT JOIN dbo.RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID     
                LEFT JOIN dbo.ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID     
                INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                INNER JOIN dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID     
                INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID     
                INNER JOIN dbo.HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
                LEFT JOIN dbo.OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT JOIN dbo.OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT JOIN dbo.UserMaster OBETUM WITH(NOLOCK) ON OBET.UserID = OBETUM.UserID     
                LEFT JOIN dbo.OnBoardingStatusMaster OBETST WITH(NOLOCK) ON OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE SS.ActionID = 7     
                AND MS.ActionTaken = 7     
                AND HSM.HiringStatusID IN (1, 2)     
                AND OBETST.OnBoardingStatusText IN ('On Hold', 'Audit Review', 'Ongoing')     
                AND CM.CompanyID = @CompanyID    
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate        
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)));     
            ---paginated Result      
            ;WITH     
                CandidateData     
                AS     
                (     
                    SELECT     
                        CM.CandidateID,     
                        CM.FirstName + ' ' + CM.LastName AS FullName,     
                        CM.Email,     
                        CM.Mobile AS PhoneNumber,     
      OAM.CreatedDate AS LastUpdatedDate,     
                        OAM.ModifiedDate AS OfferModifiedDate,     
                        OBST.ModifiedDate AS LastInteractionDate,     
                        OBETUM.DisplayUserName AS OnBoardingExecutive,     
                        OBETST.OnBoardingStatusText AS StatusText,     
                        OBET.CreatedDate AS StatusUpdatedDate,     
                        Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                        Flags.DNC AS IsDNC,     
                        ROW_NUMBER() OVER (PARTITION BY CM.CandidateID ORDER BY OAM.CreatedDate DESC, OAM.ModifiedDate DESC) AS rn     
                    FROM     
                        dbo.Selection S WITH(NOLOCK)     
                        INNER JOIN dbo.SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID     
                        INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                        INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID     
                        INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                        LEFT JOIN dbo.RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID     
                        LEFT JOIN dbo.UserMaster AM WITH(NOLOCK) ON RUT.AccountManager = AM.UserID     
                        LEFT JOIN dbo.RequirementRate RR WITH(NOLOCK) ON RM.RequirementID = RR.RequirementID     
                        INNER JOIN dbo.PayRateTypeMaster PRTM WITH(NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID     
                        INNER JOIN dbo.ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID     
                        LEFT JOIN dbo.RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID     
                        LEFT JOIN dbo.ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID     
                        INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                        INNER JOIN dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID     
                        INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID     
                        INNER JOIN dbo.HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
       LEFT JOIN dbo.OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT JOIN dbo.OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT JOIN dbo.UserMaster OBETUM WITH(NOLOCK) ON OBET.UserID = OBETUM.UserID     
                        LEFT JOIN dbo.OnBoardingStatusMaster OBETST WITH(NOLOCK) ON OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID     
                        LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
                    WHERE          
     SS.ActionID = 7     
                        AND MS.ActionTaken = 7     
                        AND HSM.HiringStatusID IN (1, 2)     
                        AND OBETST.OnBoardingStatusText IN ('On Hold', 'Audit Review', 'Ongoing')     
                        AND CM.CompanyID = @CompanyID     
      AND CM.ModifiedDate >= @EffectiveFromDate    
      AND CM.ModifiedDate <  @EffectiveToDate    
                        AND     
                        (@FilterType = 0 OR     
                        (@FilterType = 1 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                        (@FilterType = 2 AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                        (@FilterType = 3 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
                )     
            SELECT     
                CandidateID,     
                FullName,     
                Email,     
                PhoneNumber,     
                LastUpdatedDate,     
                LastInteractionDate,     
                OnBoardingExecutive,     
                StatusText,     
                StatusUpdatedDate,     
                UnSubscribedSMS,     
                IsDNC     
            FROM CandidateData     
            WHERE rn = 1     
            --  only latest per CandidateID      
            ORDER BY LastUpdatedDate DESC, OfferModifiedDate DESC      
   OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END         
           -- 4. No Activity in Last 3 Days          
   ELSE IF @CallPurpose = '4'          
   BEGIN     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(DISTINCT CM.CandidateID)     
            FROM dbo.Selection S WITH(NOLOCK)     
                INNER JOIN dbo.SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID     
                INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID     
                INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                LEFT JOIN dbo.RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID     
                LEFT JOIN dbo.UserMaster AM WITH(NOLOCK) ON RUT.AccountManager = AM.UserID     
                LEFT JOIN dbo.RequirementRate RR WITH(NOLOCK) ON RM.RequirementID = RR.RequirementID     
                INNER JOIN dbo.PayRateTypeMaster PRTM WITH(NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID     
                INNER JOIN dbo.ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID     
                LEFT JOIN dbo.RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID     
                LEFT JOIN dbo.ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID     
                INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                INNER JOIN dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID     
                INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID     
                INNER JOIN dbo.HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
                LEFT JOIN dbo.OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT JOIN dbo.OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT JOIN dbo.UserMaster OBETUM WITH(NOLOCK) ON OBET.UserID = OBETUM.UserID     
                LEFT JOIN dbo.OnBoardingStatusMaster OBETST WITH(NOLOCK) ON OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE SS.ActionID = 7     
                AND MS.ActionTaken = 7     
                AND HSM.HiringStatusID IN (1, 2)     
                AND OBETST.OnBoardingStatusText IN ('On Hold', 'Audit Review', 'Ongoing')     
                AND DATEDIFF(DAY, OAM.CreatedDate, GETDATE()) <= 3     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
     
            -- Paginated result with unique CandidateID (latest record per candidate)      
            ;WITH     
                CandidateData     
                AS     
                (     
                    SELECT     
                        CM.CandidateID,     
                        CM.FirstName + ' ' + CM.LastName AS FullName,     
                        CM.Email,     
      CM.Mobile AS PhoneNumber,     
                        OAM.CreatedDate AS LastUpdatedDate,     
                        OAM.ModifiedDate AS OfferModifiedDate,     
                        OBST.ModifiedDate AS LastInteractionDate,     
                        OBETUM.DisplayUserName AS OnBoardingExecutive,     
                        OBETST.OnBoardingStatusText AS StatusText,     
                        OBET.CreatedDate AS StatusUpdatedDate,     
                        Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                        Flags.DNC AS IsDNC,     
                        ROW_NUMBER() OVER (PARTITION BY CM.CandidateID ORDER BY OAM.CreatedDate DESC, OAM.ModifiedDate DESC) AS rn     
                    FROM     
                        dbo.Selection S WITH(NOLOCK)     
                        INNER JOIN dbo.SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID     
                        INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                        INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID     
                        INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                        LEFT JOIN dbo.RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID     
                        LEFT JOIN dbo.UserMaster AM WITH(NOLOCK) ON RUT.AccountManager = AM.UserID     
                        LEFT JOIN dbo.RequirementRate RR WITH(NOLOCK) ON RM.RequirementID = RR.RequirementID     
                        INNER JOIN dbo.PayRateTypeMaster PRTM WITH(NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID     
                        INNER JOIN dbo.ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID     
                        LEFT JOIN dbo.RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID     
                        LEFT JOIN dbo.ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID     
                        INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                        INNER JOIN dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID     
                        INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID     
                        INNER JOIN dbo.HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
                        LEFT JOIN dbo.OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT JOIN dbo.OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT JOIN dbo.UserMaster OBETUM WITH(NOLOCK) ON OBET.UserID = OBETUM.UserID     
                        LEFT JOIN dbo.OnBoardingStatusMaster OBETST WITH(NOLOCK) ON OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID     
                        LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
                    WHERE          
      SS.ActionID = 7     
                        AND MS.ActionTaken = 7     
                        AND HSM.HiringStatusID IN (1, 2)     
                        AND OBETST.OnBoardingStatusText IN ('On Hold', 'Audit Review', 'Ongoing')     
                        AND DATEDIFF(DAY, OAM.CreatedDate, GETDATE()) <= 3     
                        AND CM.CompanyID = @CompanyID     
      AND CM.ModifiedDate >= @EffectiveFromDate    
      AND CM.ModifiedDate <  @EffectiveToDate    
                        AND     
                        (@FilterType = 0 OR     
                        (@FilterType = 1 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                        (@FilterType = 2 AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                        (@FilterType = 3 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
                )     
            SELECT     
            CandidateID,     
                FullName,     
                Email,     
                PhoneNumber,     
                LastUpdatedDate,     
                LastInteractionDate,     
                OnBoardingExecutive,     
                StatusText,     
                StatusUpdatedDate,     
                UnSubscribedSMS,     
                IsDNC     
            FROM CandidateData     
            WHERE rn = 1     
            -- Only latest record per CandidateID      
            ORDER BY LastUpdatedDate DESC, OfferModifiedDate DESC      
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END      
  -- 5. Welcome Call Pending      
   ELSE IF @CallPurpose = '5'      
   BEGIN     
            -- Calculate total count (unique CandidateID)      
            SELECT @TotalCount = COUNT(DISTINCT CM.CandidateID)     
            FROM dbo.Selection S WITH(NOLOCK)     
                INNER JOIN dbo.SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID     
                INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                INNER JOIN dbo.CandidateCallConversationTxn CCCT WITH(NOLOCK) ON CM.CandidateID = CCCT.CandidateID     
                INNER JOIN dbo.CallConversation CC WITH(NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID     
                INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID     
                INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                INNER JOIN dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID     
                INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID     
                INNER JOIN dbo.HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
                LEFT JOIN dbo.OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT JOIN dbo.OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID     
                LEFT JOIN dbo.OnBoardingStatusMaster OBETST WITH(NOLOCK) ON OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE       
     SS.ActionID = 7     
                AND MS.ActionTaken = 7     
                AND HSM.HiringStatusID IN (1)     
                AND OBETST.OnBoardingStatusText IN ('On Hold', 'Audit Review', 'Ongoing')     
                AND CC.CallSummary LIKE '%Welcome call%'     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
    (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
     
            -- Paginated unique CandidateID result      
            ;WITH     
                CandidateCTE     
                AS     
                (     
                    SELECT     
                        CM.CandidateID,     
                        CM.FirstName + ' ' + CM.LastName AS FullName,     
                        CM.Email,     
                        CM.Mobile AS PhoneNumber,     
                        OAM.CreatedDate AS LastUpdatedDate,     
                        OBST.ModifiedDate AS LastInteractionDate,     
                        OBETUM.DisplayUserName AS OnBoardingExecutive,     
                        OBETST.OnBoardingStatusText AS StatusText,     
                        OBET.CreatedDate AS StatusUpdatedDate,     
                        Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                        Flags.DNC AS IsDNC,     
                        ROW_NUMBER() OVER (ORDER BY OAM.CreatedDate DESC, OAM.ModifiedDate DESC) AS RowNum     
                    FROM dbo.Selection S WITH(NOLOCK)     
                        INNER JOIN dbo.SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID     
                        INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                        INNER JOIN dbo.CandidateCallConversationTxn CCCT WITH(NOLOCK) ON CM.CandidateID = CCCT.CandidateID     
                        INNER JOIN dbo.CallConversation CC WITH(NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID     
                        INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID     
                        INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                        INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                        INNER JOIN dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID     
                        INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID     
                        INNER JOIN dbo.HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
                        LEFT JOIN dbo.OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT JOIN dbo.OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT JOIN dbo.UserMaster OBETUM WITH(NOLOCK) ON OBET.UserID = OBETUM.UserID     
                        LEFT JOIN dbo.OnBoardingStatusMaster OBETST WITH(NOLOCK) ON OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID     
                        LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
                    WHERE       
      SS.ActionID = 7     
                        AND MS.ActionTaken = 7     
                        AND HSM.HiringStatusID IN (1)     
                        AND OBETST.OnBoardingStatusText IN ('On Hold', 'Audit Review', 'Ongoing')     
                        AND CC.CallSummary LIKE '%Welcome call%'     
                        AND CM.CompanyID = @CompanyID     
      AND CM.ModifiedDate >= @EffectiveFromDate    
      AND CM.ModifiedDate <  @EffectiveToDate    
                        AND     
                        (@FilterType = 0 OR     
                        (@FilterType = 1 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                        (@FilterType = 2 AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                        (@FilterType = 3 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
      (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
                )     
            SELECT TOP (@PageSize)     
                C.*     
            FROM CandidateCTE C     
            WHERE C.RowNum > (@Offset)     
            GROUP BY       
     C.CandidateID, C.FullName, C.Email, C.PhoneNumber,      
     C.LastUpdatedDate, C.LastInteractionDate, C.OnBoardingExecutive,      
     C.StatusText, C.StatusUpdatedDate, C.UnSubscribedSMS, C.IsDNC, C.RowNum     
            ORDER BY C.RowNum;     
        END      
    -- 6. First-Day Readiness Confirmation          
   ELSE IF @CallPurpose = '6'          
   BEGIN     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(*)     
            FROM (          
     SELECT DISTINCT CM.CandidateID     
                FROM dbo.Selection S WITH(NOLOCK)     
                    INNER JOIN dbo.SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID     
                    INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                    INNER JOIN dbo.EmailToCandidateTxn ETCT WITH(NOLOCK) ON CM.CandidateID = ETCT.CandidateID     
                    INNER JOIN dbo.EmailToCandidate ERM WITH(NOLOCK) ON ERM.EmailToCandidateID = ETCT.EmailToCandidateID     
                    LEFT JOIN dbo.EmailToCandidateBCC BCC WITH(NOLOCK) ON BCC.EmailToCandidateID = ERM.EmailToCandidateID     
                    LEFT JOIN dbo.EmailToCandidateCC CC WITH(NOLOCK) ON CC.EmailToCandidateID = ERM.EmailToCandidateID     
                    LEFT JOIN dbo.FromEmailMaster FM WITH(NOLOCK) ON ERM.FromEmailID = FM.FromEmailID     
                    INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID     
                    INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                    LEFT JOIN dbo.RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID     
                    LEFT JOIN dbo.UserMaster AM WITH(NOLOCK) ON RUT.AccountManager = AM.UserID     
                    LEFT JOIN dbo.RequirementRate RR WITH(NOLOCK) ON RM.RequirementID = RR.RequirementID     
                    INNER JOIN dbo.PayRateTypeMaster PRTM WITH(NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID     
                    INNER JOIN dbo.ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID     
                    LEFT JOIN dbo.RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID    
                    LEFT JOIN dbo.ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID     
                    INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                    INNER JOIN dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID     
                    INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID     
                    INNER JOIN dbo.HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
                    LEFT JOIN dbo.OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID     
                    LEFT JOIN dbo.OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID     
                    LEFT JOIN dbo.UserMaster OBETUM WITH(NOLOCK) ON OBET.UserID = OBETUM.UserID     
                    LEFT JOIN dbo.OnBoardingStatusMaster OBETST WITH(NOLOCK) ON OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID     
                    LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
                WHERE SS.ActionID = 7     
                    AND MS.ActionTaken = 7     
                    AND HSM.HiringStatusID IN (1)     
                    AND ERM.EmailSubject LIKE '%joining Confirmation%'     
                    AND CM.CompanyID = @CompanyID     
     AND CM.ModifiedDate >= @EffectiveFromDate    
     AND CM.ModifiedDate <  @EffectiveToDate    
                    AND     
                    (@FilterType = 0 OR                      (@FilterType = 1 AND     
                    (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                    (@FilterType = 2 AND     
                    (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                    (@FilterType = 3 AND     
                    (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                    (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))          
    ) AS UniqueCandidates;     
     
            -- Paginated result         
            ;WITH     
                UniqueCandidateList     
                AS     
                (     
                    SELECT     
                        CM.CandidateID,     
                        CM.FirstName + ' ' + CM.LastName AS FullName,     
                        CM.Email,     
                        CM.Mobile AS PhoneNumber,     
                        OAM.CreatedDate AS LastUpdatedDate,     
                        OBST.ModifiedDate AS LastInteractionDate,     
                        OBETUM.DisplayUserName AS OnBoardingExecutive,     
                        OBETST.OnBoardingStatusText AS StatusText,     
                        OBET.CreatedDate AS StatusUpdatedDate,     
                        Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                        Flags.DNC AS IsDNC,     
                        ROW_NUMBER() OVER (ORDER BY CM.CandidateID DESC) AS RowNum     
                    FROM     
                dbo.Selection S WITH(NOLOCK)     
                        INNER JOIN dbo.SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID     
                        INNER JOIN dbo.CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                        INNER JOIN dbo.EmailToCandidateTxn ETCT WITH(NOLOCK) ON CM.CandidateID = ETCT.CandidateID     
                        INNER JOIN dbo.EmailToCandidate ERM WITH(NOLOCK) ON ERM.EmailToCandidateID = ETCT.EmailToCandidateID     
                        LEFT JOIN dbo.EmailToCandidateBCC BCC WITH(NOLOCK) ON BCC.EmailToCandidateID = ERM.EmailToCandidateID     
                        LEFT JOIN dbo.EmailToCandidateCC CC WITH(NOLOCK) ON CC.EmailToCandidateID = ERM.EmailToCandidateID     
                        LEFT JOIN dbo.FromEmailMaster FM WITH(NOLOCK) ON ERM.FromEmailID = FM.FromEmailID     
                        INNER JOIN dbo.RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID     
                        INNER JOIN dbo.JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID     
                        LEFT JOIN dbo.RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID     
                        LEFT JOIN dbo.UserMaster AM WITH(NOLOCK) ON RUT.AccountManager = AM.UserID     
                        LEFT JOIN dbo.RequirementRate RR WITH(NOLOCK) ON RM.RequirementID = RR.RequirementID     
                        INNER JOIN dbo.PayRateTypeMaster PRTM WITH(NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID     
                        INNER JOIN dbo.ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID     
                        LEFT JOIN dbo.RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID     
                        LEFT JOIN dbo.ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID     
                        INNER JOIN dbo.MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID     
                        INNER JOIN dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID     
                        INNER JOIN dbo.OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID     
                        INNER JOIN dbo.HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
                        LEFT JOIN dbo.OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT JOIN dbo.OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID     
                        LEFT JOIN dbo.UserMaster OBETUM WITH(NOLOCK) ON OBET.UserID = OBETUM.UserID     
                        LEFT JOIN dbo.OnBoardingStatusMaster OBETST WITH(NOLOCK) ON OBETST.OnBoardingStatusID = OBST.OnBoardingStatusID     
                        LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
                    WHERE          
      SS.ActionID = 7     
                        AND MS.ActionTaken = 7     
                        AND HSM.HiringStatusID IN (1)     
                        AND ERM.EmailSubject LIKE '%joining Confirmation%'     
                        AND CM.CompanyID = @CompanyID     
      AND CM.ModifiedDate >= @EffectiveFromDate    
      AND CM.ModifiedDate <  @EffectiveToDate    
                        AND     
                        (@FilterType = 0 OR     
                        (@FilterType = 1 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                        (@FilterType = 2 AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                        (@FilterType = 3 AND     
                        (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                        (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
                    GROUP BY          
      CM.CandidateID, CM.FirstName, CM.LastName, CM.Email, CM.Mobile,          
      OAM.CreatedDate, OBST.ModifiedDate, OBETUM.DisplayUserName, OBETST.OnBoardingStatusText,          
      OBET.CreatedDate, Flags.UnSubscribedSMS, Flags.DNC     
                )     
            SELECT *     
            FROM UniqueCandidateList     
            WHERE RowNum BETWEEN ((@PageNo - 1) * @PageSize + 1) AND (@PageNo * @PageSize);     
        END  
END

GO

