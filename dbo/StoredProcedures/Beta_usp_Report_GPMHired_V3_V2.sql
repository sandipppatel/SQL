CREATE PROCEDURE [dbo].[Beta_usp_Report_GPMHired_V3_V2]            
-- =============================================            
-- Author  : Sandip Patel            
-- Create date : 17-11-2022            
-- Description : Get All Record of GPM Report            
-- Parameters : Exec [Beta_usp_Report_GPMHired_V3_V2] '01/01/2025','03/31/2025',0,2,1 , 0          
-- Select * from UserMaster Where UserEmail Like '%mittal%'   ----1314            
-- Select * from UserMaster Where UserEmail Like '%bhavin%'   ----1479            
-- =============================================            
--Update History :-            
----------------------------------------------------------------------------------------------------            
--SrNo.                        UpdatedDate                    UpdatedBy                     Description            
--1.                           18-(Aug)-2023    Kruti Tur    Added requirement status in GPMV2 report ,CAB - 9822           
--2.         09-Apr-2025     Srishti Gaur   Added a currencysymbol as column in select       
--3.       22/may/2025     chaitali shinde          added country condition      
--4.       26-May-2025     Srishti Gaur   Added a condition ParentUserID IS NOT NULL   
----------------------------------------------------------------------------------------------------            
--DECLARE             
  @StartDate DATETIME = '01/01/2025' --'07/01/2019' --'2017-01-01'            
 ,@EndDate DATETIME = '03/31/2025' --'09/30/2019' -- '2017-12-31'            
 ,@UserID INT = 0             
 ,@RoleID INT = 11 --SDM role by default            
 ,@CompanyID TINYINT = 1            
 ,@CountryID INT = 0          
AS             
BEGIN        
 BEGIN TRY        
  SET NOCOUNT ON;        
  DECLARE @InhouserClientID INT=110        
        
  --declare @RoleID int        
  --select @RoleID=RoleID from usermaster where userID=@UserID   There is already an object named '#GPMTable' in the database.        
        
   --if start date or end date is not given get current quarter data         
  --if start date or end date is not given get current quarter data         
  IF @RoleID is null          
  BEGIN        
   SET @RoleID = 0        
  END        
  IF @UserID is null          
  BEGIN        
   SET @UserID = 0        
  END        
  IF (@CountryID is null)   -- added by chaitali      
  BEGIN        
   SET @CountryID = 0        
  END      
  --Select @UserID  as UserID, @RoleID as RoleID        
          
  IF Object_ID('tempdb..#GPMTable')IS NOT NULL        
  BEGIN        
   DROP TABLE #GPMTable        
  END        
        
  IF @StartDate IS NULL        
   SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0) --startdate of current quarter        
        
  IF @EndDate IS NULL        
   SET @EndDate = DATEADD(dd, - 1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0)) --enddate of current quarter        
        
  --Select  @StartDate, @EndDate        
        
           
   SELECT *         
  INTO #GPMTable         
  From (        
        
   SELECT         
   0 as CurrentStatus,        
   h.SubmissionByUserID as UserID        
   ,submissionUser.DisplayUserName as RecruiterName        
   ,umSDM.UserID as ParentUserID        
   ,umSDM.DisplayUserName as ParentUserName        
   --,SDMID=CASE WHEN @RoleID=2 THEN         
   --  CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END        
   --  ELSE  ISNULL(rut.SDMID,1479)        
   --  END         
   ,Amgr.UserID as AccountManagerID        
   ,Amgr.DisplayUserName as AccountManagerName        
   ,clm.ClientName        
   ,rm.RequirementCode        
   ,rm.RequirementID         
   ,jtm.JobTitleText         
   ,jtm.JobTitleID        
   ,rm.CategoryID        
   ,rm.ClientID        
   ,h.CandidateID        
           
   ,ISNULL(nullif(CONCAT (        
      CM.FirstName        
      ,' '        
      ,NULLIF(CONCAT (        
        CM.LastName        
        ,' '        
        ), ' ')        
      ), ''), CM.Email) AS CandidateName        
   ,CTM.ContractTypeText        
   ,CTM.ContractTypeID        
   ,h.EmploymentStartDate        
   ,EmploymentEndDate = ISNULL(enddate.EEDate,om.OfferAcceptedEndDate)         
   ,e.BillRate        
   ,e.PayRate        
        
   ,CASE WHEN e.PayRateTypeID=5 THEN         
     CASE WHEN CTM.ContractTypeID=7 THEN --permenant         
     e.BillRate        
     ELSE        
     e.BillRate/1896         
    END        
   WHEN e.PayRateTypeID=4 THEN  e.BillRate/158        
   WHEN  e.PayRateTypeID=3 THEN  e.BillRate/79        
   WHEN  e.PayRateTypeID=2 THEN  e.BillRate/39.50        
   ELSE E.BillRate        
   END as NewBillRate        
   ,CASE WHEN e.PayRateTypeID=5 THEN CASE WHEN CTM.ContractTypeID=7 THEN --permenant         
       E.payrate        
     ELSE          
      e.PayRate/1896          
     END        
   WHEN e.PayRateTypeID=4 THEN  e.PayRate/158        
   WHEN e.PayRateTypeID=3 THEN  e.PayRate/79        
   WHEN e.PayRateTypeID=2 THEN  e.PayRate/39.50        
   ELSE e.PayRate        
   END as NewPayRate        
   ,TotalClientDisc=ISNULL(cd.TotalClientDisc,0.0239)        
   ,PayRateFees=CASE WHEN CTM.ContractTypeID=2 THEN 1        
     WHEN CTM.ContractTypeID=7 OR RM.ClientID=@InhouserClientID THEN         
      1        
     ELSE         
      1.17              
     END         
            
   ,rm.JobTypeID as JobTypeID        
   ,(select  [dbo].UDF_GetWorkDaysRemoveWeekend(om.OfferAcceptedStartDate,(CASE WHEN ISNULL(enddate.EEDate,om.OfferAcceptedEndDate) < GETDATE() THEN ISNULL(enddate.EEDate,om.OfferAcceptedEndDate) ELSE  GETDATE() END))) as WorkingDays        
   --,(select  [dbo].UDF_GetWorkDaysRemoveWeekend(om.OfferAcceptedStartDate,(CASE WHEN om.OfferAcceptedEndDate < GETDATE() THEN om.OfferAcceptedEndDate ELSE  GETDATE() END))) as WorkingDays        
   --,(DATEDIFF(month, om.OfferAcceptedStartDate, dateadd(day,1,EOMONTH(CASE WHEN om.OfferAcceptedEndDate < GETDATE() THEN om.OfferAcceptedEndDate ELSE  GETDATE() END))) * 22) as WorkingDays        
   --, DATEDIFF(DD, CASE WHEN om.OfferAcceptedEndDate > @StartDate THEN om.OfferAcceptedEndDate ELSE  @StartDate END, CASE WHEN om.OfferAcceptedEndDate < @EndDate THEN om.OfferAcceptedEndDate ELSE  @EndDate END) as WorkingDays        
   --,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp        
   ,0 MarkupAmount        
   --,RR.Commission        
   ,RR.PayRateToCandidate -- added by kruti        
   ,clp.RepliedWithOthertext as DirectHireFee        
   ,StatusName      
   ,CountryName  as Country    -- added by chaitali      
   FROM VW_Hired h WITH(NOLOCK)        
    INNER JOIN CandidateMaster CM  WITH (NOLOCK) ON CM.CandidateID = h.CandidateID        
    INNER JOIN RequirementMaster RM  WITH (NOLOCK) ON RM.RequirementID = h.RequirementID         
    LEFT JOIN JobTitleMaster jtm WITH(NOLOCK) ON jtm.JobtitleID = RM.JobtitleID        
    INNER JOIN UserMaster submissionUser  WITH (NOLOCK) ON submissionUser.UserID = h.SubmissionByUserID         
    INNER JOIN RequirementUserTxn rut  WITH (NOLOCK) ON rut.RequirementID = h.RequirementID         
    left JOIN UserMaster AMgr  WITH (NOLOCK) ON Amgr.UserID = rut.AccountManager        
    left JOIN UserMaster umSDM  WITH (NOLOCK) ON umSDM.UserID = rut.SDMID          
    --CASE WHEN @RoleID=2 THEN         
    --  CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END        
    --  ELSE  ISNULL(rut.SDMID,1479) END        
    LEFT JOIN (        
      SELECT ClientID        
       ,Sum(CASE         
         WHEN DiscountPercentage >= 1        
          THEN DiscountPercentage / 100        
         ELSE DiscountPercentage        
         END) AS TotalClientDisc        
      FROM ClientDiscount  CD WITH (NOLOCK)         
      WHERE CD.DiscountTypeID=4        
      GROUP BY ClientID        
      ) cd ON cd.ClientID = rm.ClientID         
    LEFT  JOIN -- added by kruti       
            
     (        
      SELECT ClientID,RepliedWithOthertext        
               
      from [CheckListProcessTXN] clptxn WITH (NOLOCK)          
      inner join CheckListSubProcessMaster clspm on clspm.SubProcessID = clptxn.CheckListSubProcessID        
      WHERE clspm.SubProcessName = 'Direct Hire Fee %' and clptxn.CompanyID = @CompanyID        
              
      ) clp ON clp.ClientID = rm.ClientID         
            
            
              
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK)         
     ON RR.RequirementID = RM.RequirementID        
    INNER JOIN OfferAcceptedTXN oat WITH (NOLOCK)          
     ON oat.MultipleSelectionID = h.MultipleSelectionID        
    INNER JOIN OfferAcceptedMaster om WITH (NOLOCK)          
     ON om.OfferAcceptedID = oat.OfferAcceptedID        
    INNER JOIN ContractTypeMaster CTM WITH (NOLOCK)          
     ON CTM.ContractTypeID= om.ContractTypeID        
    LEFT JOIN Employment E WITH(NOLOCK)         
     ON E.EmploymentOATXNID = h.EmploymentOATXNID        
    LEFT OUTER JOIN (        
      SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate        
      FROM EmploymentEnd ED WITH(NOLOCK)         
      WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)        
        WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID         
        GROUP BY ED1.EmploymentOATXNID)        
      ) enddate ON enddate.EmploymentOATXNID = h.EmploymentOATXNID        
    INNER JOIN ClientMaster clm WITH (NOLOCK)          
     ON clm.ClientID = rm.ClientID       
 INNER JOIN CountryMaster COUNTRY WITH (NOLOCK) ON COUNTRY.CountryID = rm.CountryID      --added by chaitali      
        
   Where         
    ((@RoleID in (28,11) and @UserID > 0 and  umSDM.UserID = @UserID  )        
    OR        
    (@RoleID in (2) and @UserID > 0 and AMgr.UserID = @UserID)        
           
     OR        
     ((@UserID = 0 and @RoleID in (2,11,28)) and 1=1)        
     )        
    and h.ActionTakenDate between @startDate and @Enddate        
    and h.EmploymentProjectStatusMasterID  IN (1,10,11)        
    and RM.CompanyID = @CompanyID       
 and ((@CountryID > 0  and @CountryID =  RM.CountryID) OR ( @CountryID = 0 and 1=1))    
        
  UNION ALL        
        
  SELECT  1 as CurrentStatus,        
   c.SubmissionByUserID UserID        
   ,submissionUser.DisplayUserName as RecruiterName        
   ,umSDM.UserID as ParentUserID        
   ,umSDM.DisplayUserName as ParentUserName        
   ,Amgr.UserID as AccountManagerID        
   ,Amgr.DisplayUserName as AccountManagerName        
   --,SDMID=CASE WHEN @RoleID=2 THEN         
   --  CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END        
   --  ELSE  ISNULL(rut.SDMID,1479)        
   --  END          
   ,CLM.ClientName        
   ,rm.RequirementCode        
   ,rm.RequirementID         
   ,jtm.JobTitleText         
   ,jtm.JobTitleID        
   ,rm.CategoryID        
   ,rm.ClientID        
   ,cm.CandidateID        
   ,ISNULL(nullif(CONCAT (        
      CM.FirstName        
      ,' '        
      ,NULLIF(CONCAT (        
        CM.LastName        
        ,' '        
        ), ' ')        
      ), ''), CM.Email) AS CandidateName        
   ,CTM.ContractTypeText        
   ,CTM.ContractTypeID        
   ,e.EmploymentStartDate        
   ,EmploymentEndDate = ISNULL(enddate.EEDate,om.OfferAcceptedEndDate)         
   ,e.BillRate        
   ,e.PayRate        
        
   ,CASE WHEN e.PayRateTypeID=5 THEN         
     CASE WHEN CTM.ContractTypeID=7 THEN --permenant         
     e.BillRate        
     ELSE        
     e.BillRate/1896         
    END        
   WHEN e.PayRateTypeID=4 THEN  e.BillRate/158        
   WHEN  e.PayRateTypeID=3 THEN  e.BillRate/79        
   WHEN  e.PayRateTypeID=2 THEN  e.BillRate/39.50        
   ELSE E.BillRate        
   END as NewBillRate        
   ,CASE WHEN e.PayRateTypeID=5 THEN CASE WHEN CTM.ContractTypeID=7 THEN --permenant         
       E.payrate        
 ELSE          
      e.PayRate/1896          
     END        
   WHEN e.PayRateTypeID=4 THEN  e.PayRate/158        
   WHEN  e.PayRateTypeID=3 THEN  e.PayRate/79        
   WHEN  e.PayRateTypeID=2 THEN  e.PayRate/39.50        
   ELSE E.PayRate        
   END as NewPayRate        
   ,TotalClientDisc=ISNULL(cd.TotalClientDisc,0.0239)        
   ,PayRateFees=CASE WHEN CTM.ContractTypeID=2 THEN 1        
     WHEN CTM.ContractTypeID=7 OR RM.ClientID=@InhouserClientID THEN         
      1        
     ELSE         
      1.17              
     END         
   ,rm.JobTypeID as JobTypeID        
   ,(select  [dbo].UDF_GetWorkDaysRemoveWeekend(c.OfferAcceptedStartDate,(CASE WHEN c.ActionTakenDate < GETDATE() THEN c.ActionTakenDate ELSE  GETDATE() END))) as WorkingDays        
   , 0 MarkupAmount        
   --,RR.Commission        
           
   ,RR.PayRateToCandidate -- added by kruti        
   ,clp.RepliedWithOthertext as DirectHireFee        
   ,StatusName        
   ,CountryName  as Country  --- added by chaitali      
  FROM [dbo].[VW_Concluded] C        
  INNER JOIN OfferAcceptedTXN oat WITH (NOLOCK) ON oat.MultipleSelectionID = c.MultipleSelectionID        
  INNER JOIN OfferAcceptedMaster om WITH (NOLOCK) ON om.OfferAcceptedID = oat.OfferAcceptedID        
  INNER JOIN ContractTypeMaster CTM WITH (NOLOCK) ON CTM.ContractTypeID= om.ContractTypeID        
  LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = oat.OfferAcceptedTXNID        
            
  LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID        
  INNER JOIN RequirementMaster rm WITH (NOLOCK)  ON rm.RequirementID = c.RequirementID        
  INNER JOIN Candidatemaster cm WITH (NOLOCK) ON cm.CandidateID = c.CandidateID        
           
  INNER JOIN RequirementUserTxn rut  WITH (NOLOCK) ON rut.RequirementID = rm.RequirementID        
  LEFT JOIN UserMaster umSDM  WITH (NOLOCK) ON umSDM.UserID = rut.SDMID        
  LEFT JOIN UserMaster Amgr  WITH (NOLOCK) ON Amgr.UserID = rut.AccountManager        
   --CASE WHEN @RoleID=2 THEN         
   --  CASE WHEN rut.AccountManager=0 THEN 12 ELSE ISNULL(RUT.AccountManager,12) END        
   --  ELSE  ISNULL(rut.SDMID,1479) END        
        
  INNER JOIN UserMaster submissionUser  WITH (NOLOCK) ON submissionUser.UserID = c.SubmissionByUserID         
        
  INNER JOIN ClientMaster clm WITH (NOLOCK)          
   ON clm.ClientID = rm.ClientID        
  INNER JOIN JobTitleMaster jtm WITH (NOLOCK)          
   ON jtm.JobTitleID = rm.JobTitleID        
          
  LEFT JOIN (        
   SELECT ClientID        
    ,Sum(CASE         
      WHEN DiscountPercentage >= 1        
       THEN DiscountPercentage / 100        
      ELSE DiscountPercentage        
      END) AS TotalClientDisc        
   FROM ClientDiscount  CD WITH (NOLOCK)         
   WHERE CD.DiscountTypeID=4        
   GROUP BY ClientID        
   ) cd ON cd.ClientID = rm.ClientID         
           
   LEFT  JOIN -- added by kruti        
            
     (        
      SELECT ClientID,RepliedWithOthertext        
               
      from [CheckListProcessTXN] clptxn WITH (NOLOCK)          
      inner join CheckListSubProcessMaster clspm on clspm.SubProcessID = clptxn.CheckListSubProcessID        
      WHERE clspm.SubProcessName = 'Direct Hire Fee %' and clptxn.CompanyID = @CompanyID        
              
      ) clp ON clp.ClientID = rm.ClientID         
            
             
  LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK)         
   ON RR.RequirementID = RM.RequirementID        
  LEFT OUTER JOIN (        
    SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate        
    FROM EmploymentEnd ED WITH(NOLOCK)         
    WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)        
      WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID         
      GROUP BY ED1.EmploymentOATXNID)        
    ) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID        
    INNER JOIN CountryMaster COUNTRY WITH (NOLOCK) ON COUNTRY.CountryID = rm.CountryID --- added by chaitali      
  WHERE c.EmploymentProjectStatusMasterID NOT IN (1,10,11)        
    AND CAST( c.ActionTakenDate  AS DATE)         
      BETWEEN  CAST(ISNULL(@StartDate, c.ActionTakenDate ) AS DATE)        
      AND CAST(ISNULL(@EndDate, c.ActionTakenDate ) AS DATE)        
            
    AND ((@RoleID in (28,11) and @UserID > 0 and  umSDM.UserID = @UserID)        
		  OR        
		 (@RoleID in (2) and @UserID > 0 and AMgr.UserID = @UserID)        
		  OR        
		 ((@UserID = 0 and @RoleID in (2,11,28)) and 1=1)        
		 )        
		and RM.CompanyID = @CompanyID      
	 AND ((@CountryID > 0  and @CountryID =  RM.CountryID) OR ( @CountryID = 0 and 1=1)) 
 


   )final        
        
  --Select Count(1) from #GPMTable        
          
;WITH GPM_CTE AS    
(    
  SELECT         
     CurrentStatus        
    ,UserID        
    ,RecruiterName        
    ,ParentUserID = CASE WHEN @RoleID = 11 THEN ParentUserID ELSE AccountManagerID END        
    ,ParentUserName = CASE WHEN @RoleID = 11 THEN ParentUserName ELSE AccountManagerName END         
    ,ClientName        
    ,RequirementCode        
    ,RequirementID         
    ,JobTitleText         
    ,CandidateID        
    ,CandidateName        
    ,ContractTypeText        
    ,EmploymentStartDate        
    ,EmploymentEndDate        
    
    ,BillRate = CASE WHEN ClientID = @InhouserClientID THEN 0 ELSE BillRate END        
    ,PayRate = CASE WHEN ClientID = @InhouserClientID THEN 0 ELSE PayRate END        
    
    ,ActualBillRate = CASE     
        WHEN ClientID = @InhouserClientID THEN 0     
        ELSE CASE     
          WHEN NewBillRate > 0 THEN CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID, CONVERT(DECIMAL(8,2), NewBillRate)))     
          ELSE 0     
        END     
      END        
    
    ,ActualPayRate = CASE     
        WHEN ClientID = @InhouserClientID THEN 0     
        ELSE CONVERT(DECIMAL(8,2), (newPayRate * PayRateFees))     
      END        
    
    ,GrossProfit = CAST(CASE     
        WHEN ClientID = @InhouserClientID THEN 0     
        ELSE CASE     
          WHEN JobTypeID IN (5) THEN (((CONVERT(DECIMAL(8,2), ISNULL(PayRateToCandidate, 0) * ISNULL(DirectHireFee, 0))) / 100) / 1080)     
          ELSE (    
            CASE     
              WHEN NewBillRate > 0 THEN CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID, CONVERT(DECIMAL(8,2), NewBillRate)))     
              ELSE 0     
            END    
          ) - CONVERT(DECIMAL(8,2), ISNULL(newPayRate, 0) * ISNULL(PayRateFees, 0))    
        END    
      END AS DECIMAL(10,2))    
    
    ,GrossProfitMargin = CONVERT(DECIMAL(10,2), CASE     
        WHEN JobTypeID IN (5) THEN CONVERT(DECIMAL(8,2), ISNULL(DirectHireFee, 0))    
        ELSE (    
          (    
            (    
              CASE     
                WHEN NewBillRate > 0 THEN CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID, CONVERT(DECIMAL(8,2), NewBillRate)))     
                ELSE 0     
              END    
            ) - CONVERT(DECIMAL(8,2), ISNULL(newPayRate, 0) * ISNULL(PayRateFees, 0))    
          ) / BillRate    
        ) * 100    
      END)    
    
    ,JobTypeID        
    ,WorkingDays        
    ,NetRevenue = (WorkingDays * 8) * CASE WHEN ClientID = @InhouserClientID THEN 0 ELSE BillRate END    
    
    ,Profit = CAST(    
        (WorkingDays * 8) * CASE     
          WHEN ClientID = @InhouserClientID THEN 0     
          ELSE CASE     
            WHEN JobTypeID IN (5) THEN ((CONVERT(DECIMAL(8,2), (newPayRate * PayRateFees)) * DirectHireFee) / (100 * 1080))    
            ELSE (    
              CASE     
                WHEN NewBillRate > 0 THEN CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RequirementID, CONVERT(DECIMAL(8,2), NewBillRate)))     
                ELSE 0     
              END    
            ) - CONVERT(DECIMAL(8,2), (newPayRate * PayRateFees))    
          END    
        END    
      AS DECIMAL(10,2))    
    
    ,MarkupAmount = CONVERT(DECIMAL(10,2), CASE     
        WHEN PayRate > 0 THEN ((BillRate / PayRate) - 1) * 100    
        ELSE 0    
      END)    
    
    ,Country    
    ,RequirementStatus = StatusName    
  FROM #GPMTable    
)    
    
SELECT *    
FROM GPM_CTE    
WHERE ParentUserID IS NOT NULL    
ORDER BY CurrentStatus ASC, EmploymentStartDate DESC;    
            
  DROP Table #GPMTable        
 END TRY        
        
 BEGIN CATCH        
  EXEC dbo.Usperrorhandling        
 END CATCH;        
END

GO

