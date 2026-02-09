  
CREATE PROCEDURE[Usp_SC_QBTEmployeeData_EmployeewiseTimeSheet]  
/*  
 Author  : Shailesh Desai  
 Created date: 11-FEB-2025  
 Description : Get QBTEmployeeData_ClientwiseTimeSheet.......  
  Parameters : Exec [Usp_QBTEmployeeData_EmployeewiseTimeSheet]   '2,3,4',0       
*/  
  @QBTimesheetWorkedHoursIDs VARCHAR(500) =  0,  
 @flage BIT = 1,  
 @ClientId INT = 0,  
 @CompanyID int =0 
AS         
BEGIN            
 BEGIN TRY  
 SET NOCOUNT ON;   
   
  SELECT   InvoiceTermID AS Terms  
    ,TermsDays AS Termsindays  
    ,InvoiceDiscountID AS DiscountType  
    ,DiscountPercentage AS DiscountPercentage  
    ,IsPreApplied  
  FROM ClientInvoiceConfigMaster  
  WHERE ClientID = @ClientId  
  
   
  IF OBJECT_ID('tempdb..#SelectForInv') IS NOT NULL  
   BEGIN   
    DROP TABLE #SelectForInv  
   END   
    
  SELECT    
   QBTimesheetWorkedHoursID,  
   REPLACE(ISNULL(CMM.FirstName,''),' ','') +' '+ RTRIM(ISNULL(CMM.LastName,'')) as EmployeeName,   
   QBTDated,  
   QBTHoursWorked,  
   Map.ClientName,  
   QBTNotes,  
   --ISNULL(CEBR.EffectiveBillRate,0) As PayRate,  
   (SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate  
    FROM CandidateEffectiveBillRate CB WITH (NOLOCK)  
     LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID  
    WHERE cb.EmploymentMasterID = QB.EmploymentMasterID  
      --AND CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID  
      AND (((QBTW.QBTPayRollTypeID in (14,15,16,18,20,21,22))  
        AND CB.QBTPayRollTypeID  = 9)  
        OR   
        ((QBTW.QBTPayRollTypeID in (17,19))  
        AND CB.QBTPayRollTypeID  = 10)  
        OR  
        ((QBTW.QBTPayRollTypeID not in (14, 15,16,18,20,21,22)) and   
        CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID))  
    ORDER BY CASE  
         WHEN CAST(CE.EffectiveDate AS DATE) > CAST(QBTW.QBTDated AS DATE)  
         THEN CE.EffectiveDate  
         END ASC,  
         CASE  
         WHEN CAST(CE.EffectiveDate AS DATE) <= CAST(QBTW.QBTDated AS DATE)  
         THEN CE.EffectiveDate  
         END DESC , CE.CreatedDate DESC  
    ) As PayRate,  
  
   CAST(QBTHoursWorked * ISNULL((SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate  
    FROM CandidateEffectiveBillRate CB WITH (NOLOCK)  
     LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID  
    WHERE cb.EmploymentMasterID = QB.EmploymentMasterID  
      --AND CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID  
      AND (((QBTW.QBTPayRollTypeID in (14,15,16,18,20,21,22))  
        AND CB.QBTPayRollTypeID  = 9)  
        OR   
        ((QBTW.QBTPayRollTypeID in (17,19))  
        AND CB.QBTPayRollTypeID  = 10)  
        OR  
        ((QBTW.QBTPayRollTypeID not in (14, 15,16,18,20,21,22)) and   
        CB.QBTPayRollTypeID = QBTW.QBTPayRollTypeID))  
    ORDER BY CASE  
         WHEN CAST(CE.EffectiveDate AS DATE) > CAST(QBTW.QBTDated AS DATE)  
         THEN CE.EffectiveDate  
         END ASC,  
         CASE  
         WHEN CAST(CE.EffectiveDate AS DATE) <= CAST(QBTW.QBTDated AS DATE)  
         THEN CE.EffectiveDate  
         END DESC , CE.CreatedDate DESC  
    ),0) as decimal(8,2)) As Amount,  
    ISNULL(Map.Address1,'') AS Address1  
   --ISNULL(Map.Address1,'') +' '+ RTRIM(ISNULL(Map.CityName,'')) +' '+ RTRIM(ISNULL(Map.StateShortName,'')) +' '+ RTRIM(ISNULL(Map.ZIPCode,'')) as ClientAddress  
   ,RTRIM(ISNULL(Map.CityName,'')) +', '+ RTRIM(ISNULL(Map.StateShortName,'')) +' '+ RTRIM(ISNULL(Map.ZIPCode,'')) as ClientAddress     
   ,QBTW.QBTPayRollTypeID  
   ,QBTP.QBTPayRollTypeText     
   ,Map.AddressID  
   ,QB.ClientID  
   ,EMM.EmploymentMasterID  
   ,CostCenterNumber = CCN.CostCenterNumber         
   ,EmployeeSID = CCN.EmployeeSID               
   ,HiringManager = CCN.ClientHiringManagerName     
   ,Department = CCN.DepartmentName  
   ,Descrition = CCN.ShiftPreference + CCN.ShortName + ' ' + CCN.DepartmentName        
   ,Map.CityName AS City  
   INTO #SelectForInv  
   FROM QBTimesheet QB WITH(NOLOCK)  
     INNER JOIN QBTimesheetWorkedHours QBTW WITH(NOLOCK)  ON QBTW.QBTimesheetID = QB.QBTimesheetID  
     INNER JOIN EmploymentMaster EMM WITH(NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID  
     INNER join CandidateMaster CMM WITH(NOLOCK) ON CMM.CandidateID=EMM.CandidateID  
     INNER JOIN CandidateEffectiveBillRate CBR WITH(NOLOCK) ON CBR.EmploymentMasterID = EMM.EmploymentMasterID  
     LEFT JOIN (SELECT RM.CostCenterNumber  
        ,EOTxn.EmploymentOATXNID  
        ,DM.DepartmentName  
        ,CHM.ClientHiringManagerName          
        ,CASE WHEN E.ShiftPreference = 1 THEN '1st Shift:'   
         WHEN E.ShiftPreference = 2 THEN '2nd Shift:'   
         WHEN E.ShiftPreference = 3 THEN '3rd Shift:'   
         ELSE '1st Shift:' END AS ShiftPreference  
        ,CLM.ShortName  
        ,CM.EmployeeSID  
        FROM Selection S WITH (NOLOCK)  
          INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID  
          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
          Inner Join ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID  
          Inner Join DepartmentMaster DM  WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID  
          INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
          INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
          INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
          LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
          LEFT JOIN EmploymentMaster EM WITH (NOLOCK) ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID            
          Inner Join RequirementHiringManagerTxn RHT WITH(NOLOCK) ON RHT.RequirementID = RM.RequirementID  
          INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHT.ClientHiringManagerID  
          Left Join Employment E  WITH (NOLOCK) ON E.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
          INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID  
		  WHERE S.CompanyID = @CompanyID
        ) AS CCN ON CCN.EmploymentOATXNID = CBR.EmploymentOATXNID       
     INNER JOIN  
         (  
         SELECT Map1.FinanceClientID,  
        FCM.ClientName,  
        CM.Mobile,  
        CM.Fax,  
        CM.Email,  
        AM.AddressID,  
        AM.Address1,  
        AM.Address2,  
        CTM.CityName,  
        SM.StateShortName,  
        ZM.ZIPCode,  
        ROW_NUMBER() OVER(PARTITION BY Map1.FinanceClientID ORDER BY Map1.FinanceClientID) DensNo  
         FROM FinanceSourceProsClientMapping Map1 WITH (NOLOCK)  
          LEFT JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = Map1.FinanceClientID  
          LEFT JOIN ClientMaster CM WITH (NOLOCK) ON Map1.CLIENTID = CM.ClientID  
          LEFT JOIN ClientAddressTxn CAT WITH (NOLOCK) ON CAT.CLIENTID = CM.ClientID  
          LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CAT.AddressID  
          LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID  
          LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID  
          LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CTM.StateID  
         ) AS Map ON Map.FinanceClientID = QB.ClientID  
         AND DensNo = 1  
     Left Join QBTPayRollTypeMaster QBTP WITH(NOLOCK)  ON QBTP.QBTPayRollTypeID = QBTW.QBTPayRollTypeID  
     INNER join dbo.Split(@QBTimesheetWorkedHoursIDs, ',') tb on tb.Data = QBTW.QBTimesheetWorkedHoursID  
     WHERE QB.CompanyID = @CompanyID
     
   IF @flage > 0  
    BEGIN       
  
     SELECT  Stuff((Select ','+ RTRIM(LTRIM(STR(S.QBTimesheetWorkedHoursID))) FROM #SelectForInv S   
         WHERE S.ClientID = A.Clientid and S.EmployeeName = A.EmployeeName   
          AND S.QBTPayRollTypeID = A.QBTPayRollTypeID and S.PayRate = A.PayRate  
         FOR XML PATH('')), 1,1,'') AS QBTimesheetWorkedHoursID,   
      A.EmployeeName ,   
      MAX(A.QBTDated) AS QBTDated,  
      REPLACE(SUM(A.QBTHoursWorked), ':','.') AS QBTHoursWorked,  
      A.ClientName,  
      Stuff((Select distinct ','+ ISNULL(S.QBTNotes,'') FROM #SelectForInv S   
         WHERE S.ClientID = A.Clientid  and S.EmployeeName = A.EmployeeName   
          AND S.QBTPayRollTypeID = A.QBTPayRollTypeID and S.PayRate = A.PayRate  
         FOR XML PATH('')), 1,1,'') AS QBTNotes,  
      --QBTNotes = (Select top 1 ISNULL(S.QBTNotes,'') FROM #SelectForInv S   
      --   WHERE S.ClientID = A.Clientid  and S.EmployeeName = A.EmployeeName   
      --    AND S.QBTPayRollTypeID = A.QBTPayRollTypeID and S.PayRate = A.PayRate),  
      A.PayRate,  
      SUM(A.Amount) AS Amount,  
      A.ClientAddress,  
      A.QBTPayRollTypeID,  
      A.AddressID,  
      A.Address1,  
      A.ClientID,  
      A.QBTPayRollTypeText as PayrollType ,  
      A.EmploymentMasterID,  
      A.CostCenterNumber  
      ,A.EmployeeSID  
      ,A.HiringManager  
      ,A.Department  
      ,A.City  
      ,A.Descrition        
      FROM #SelectForInv A  
      GROUP BY A.EmployeeName, A.ClientName, --A.QBTNotes,   
      A.PayRate, A.ClientAddress, A.QBTPayRollTypeID, A.AddressID,A.Address1, A.ClientID,A.QBTPayRollTypeText,A.EmploymentMasterID ,A.CostCenterNumber,A.EmployeeSID,A.HiringManager,A.Department  
      ,A.City,A.Descrition  
  
    END   
   ELSE IF @flage <= 0  or @flage IS NULL    
    BEGIN  
     Select QBTimesheetWorkedHoursID,  EmployeeName ,   
      QBTDated,  
      QBTHoursWorked,  
      ClientName,  
      QBTNotes,  
      PayRate,  
      Amount,  
      Address1,        
      ClientAddress,  
      QBTPayRollTypeID,  
      AddressID,  
      ClientID,  
      QBTPayRollTypeText as PayrollType,  
      EmploymentMasterID  
      ,CostCenterNumber  
      ,EmployeeSID  
      ,HiringManager  
      ,Department  
      ,City  
      ,Descrition  
      from #SelectForInv  
      ORDER BY QBTDated ASC  
  
    END  
      
       
    DROP TABLE #SelectForInv  
  
 SET NOCOUNT OFF;  
 END TRY         
 BEGIN CATCH  
   EXEC uspErrorHandling   
 END CATCH;  
END

GO

