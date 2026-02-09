CREATE PROCEDURE[Usp_SC_QBTEmployeeData_ClientwiseTimeSheet]  
/*  
 Author  : Shailesh Desai  
 Created date: 11-Feb-2025  
 Description : Get QBTEmployeeData_ClientwiseTimeSheet.......  
  Parameters : Exec [Usp_QBTEmployeeData_ClientwiseTimeSheet] 1 , 20, 20        
*/  
 @PageNo INT=1,  
 @PageSize INT=0,  
 @ClientID int =0,
 @CompanyID int =0 
AS         
BEGIN            
 BEGIN TRY  
 SET NOCOUNT ON;
    
  DECLARE @WeekDay VARCHAR(50)  
  SET @WeekDay = (Select Weekend from FinanceClientMaster WHere FinanceClientID = @ClientID)  
  
    SELECT QB.QBTimesheetID,  
   QBTimesheetWorkedHoursID,  
   REPLACE(IsNULL(CMM.FirstName,''),' ','') +' '+ rtrim(isnull(CMM.LastName,'')) as EmployeeName, QB.EmploymentMasterID,  
   QBTDated,  
   QBTHoursWorked,  
   FCM.ClientName,  
   QBTNotes,   
   (  
    SELECT TOP 1  ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate)  AS EffectiveBillRate  
    FROM CandidateEffectiveBillRate CB WITH (NOLOCK)  
     LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID  
    WHERE cb.EmploymentMasterID = QB.EmploymentMasterID  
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
   QB.ClientID,     
   CAST(QBTHoursWorked * ISNULL(  
    (  
    SELECT TOP 1 ISNULL(CE.EffectiveBillRate, CB.EffectiveBillRate) EffectiveBillRate  
    FROM CandidateEffectiveBillRate CB WITH (NOLOCK)  
     LEFT JOIN CandidateEffectiveBillRateCommentTxn CE WITH (NOLOCK) ON CB.CandidateEffectiveBillRateID = CE.CandidateEffectiveBillRateID  
    WHERE cb.EmploymentMasterID = QB.EmploymentMasterID        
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
   QPTM.QBTPayRollTypeText,    
   WeekDates = (Select WeekDates from [dbo].Udf_GetWeeklyDatesByClient(QB.QBTYear , @ClientID, QB.QBTWeekNo)),  
   QB.QBTWeekNo,  
   COUNT(0) over() as TotalCount     
   FROM QBTimesheet QB WITH(NOLOCK)  
    INNER JOIN QBTimesheetWorkedHours QBTW ON QBTW.QBTimesheetID = QB.QBTimesheetID    
     INNER JOIN EmploymentMaster EMM WITH(NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID  
     INNER join CandidateMaster CMM WITH(NOLOCK) ON CMM.CandidateID=EMM.CandidateID  
     INNER Join FinanceClientMaster FCM ON FCM.FinanceClientID = QB.ClientID       
     Left Join QBTPayRollTypeMaster QPTM ON QPTM.QBTPayRollTypeID = QBTW.QBTPayRollTypeID       
    INNER JOIN QBTimesheetApprovedTxn QBTA WITH(NOLOCK) ON QBTA.QBTimesheetID = QB.QBTimesheetID  
     WHERE    
        QB.ClientId = @ClientID  
     AND QBTW.QBTIsBillable = 1   
     AND QBTW.IsDeleted = 0       
     AND (QB.IsInvoice IS NULL OR QB.IsInvoice = 0)  
     AND  QBTHoursWorked > 0   
     AND QBTA.IsApproved = 1  
     AND EXISTS (Select 1 from CandidateEffectiveBillRate CBR WITH(NOLOCK)  
        INNER JOIN CandidateEffectiveBillRateCommentTxn CBRT WITH(NOLOCK) ON CBR.CandidateEffectiveBillRateID = CBRT.CandidateEffectiveBillRateID  
        Where EmploymentMasterID = QB.EmploymentMasterID and CBRT.IsStatus = 1  
        )
	AND QB.CompanyID = @CompanyID
  
   Order by QBTW.QBTimesheetWorkedHoursID  
     
  SET NOCOUNT OFF  
 END TRY         
 BEGIN CATCH  
   EXEC uspErrorHandling   
 END CATCH;  
END

GO

