  
create PROCEDURE [dbo].[USP_SC_Report_WorkersCompensationAuditSummary]  
--===============================================================  
-- Owner  : Shailesh Desai  
-- Created On : 18-08-2025  
-- Objective : Create a report for Worker’s compensation audit summary.  
-- Parameters : Exec USP_SC_Report_WorkersCompensationAuditSummary 1,50, '2016-01-01 00:00:000', '2016-07-31 00:00:000'  
--===============================================================  
 @PageNo INT = 0,  
 @PageSize INT = 20,  
 @StartDate Datetime = null,  
 @EndDate Datetime = null  
as  
BEGIN  
  
 SET NOCOUNT ON;  
  
 DECLARE @FirstRec INT = 0  
 SELECT @FirstRec = (@PageNo - 1) * @PageSize  
  
    
 BEGIN TRY  
   
  SELECT  E.EmploymentStartDate As StartDate,                      
    CLM.ClientName,  
	RM.RequirementID,
    RM.RequirementCode,  
    [dbo].[udf_StripHTML] (RM.RequirementJobDescription) RequirementJobDescription,   
    JTM.JobTitleText,  
	CM.CandidateID,
    ISNULL(nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),''), CM.Email)AS CandidateName,  
                UM.DisplayUserName as AccountManager,  
    stateMst.StateName,  
    (COUNT(1) OVER ()) AS TotalCount                                                                                                                             
          FROM Selection S WITH (NOLOCK)  
               INNER JOIN MultipleSelection MS WITH (NOLOCK)   
                    ON MS.SelectionID = S.SelectionID  
               INNER JOIN SingleSelection SS WITH(NOLOCK)   
     ON SS.SelectionID = MS.SelectionID    
               INNER JOIN CandidateMaster AS CM WITH (NOLOCK)   
                    ON CM.CandidateID = S.CandidateID  
               INNER JOIN RequirementMaster RM WITH (NOLOCK)   
                    ON RM.RequirementID = S.RequirementID  
               LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK)   
                    ON RUT.RequirementID = RM.RequirementID  
      LEFT JOIN UserMaster UM WITH(NOLOCK)  
     ON UM.UserID = RUT.AccountManager   
               LEFT JOIN ClientMaster CLM WITH (NOLOCK)   
                    ON CLM.ClientID = RM.ClientID  
               LEFT JOIN JobTitleMaster JTM WITH (NOLOCK)   
                    ON JTM.JobTitleID = RM.JobTitleID                        
               LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK)   
                    ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
               LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)   
                    ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
               LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)   
                    ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
               LEFT OUTER JOIN Employment AS E WITH (NOLOCK)   
                    ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID                                                                  
               LEFT OUTER JOIN (  
                    SELECT EmploymentOATXNID,EmploymentExpectedEndDate,  
                    ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank  
                    FROM EmploymentEnd  WITH (NOLOCK)                   
                    ) EE ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1  
    left join RequirementLocation rl on rl.RequirementID=RM.RequirementID  
    left join AddressMaster ram on ram.AddressID=rl.AddressID  
    left join ZIPCodeMaster rzm on rzm.ZIPCodeID=ram.ZIPCodeID  
    left join CityMaster rcm on rcm.CityID=rzm.CityID  
    left join StateMaster stateMst on rcm.StateID=stateMst.StateID  
    WHERE   
      CAST(E.EmploymentStartDate as date) BETWEEN @StartDate AND @EndDate  
   --  CAST(E.EmploymentStartDate as date) <= CAST(@EndDate as date)     
    --  And CAST(ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate) as Date) >= CAST(@StartDate as Date)    
     AND RM.ClientID <> 110         
     AND OAM.HiringStatusID = 2  
     AND CLM.ClientAccountTypeID  = 1  
     AND MS.ActionTaken=7    
     AND SS.ActionID = 7    
   Order by E.EmploymentStartDate  
   OFFSET @FirstRec Rows  
   FETCH NEXT @PageSize Rows ONLY  
    OPTION(RECOMPILE);  
  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH   
 SET NOCOUNT ON;  
END

GO

