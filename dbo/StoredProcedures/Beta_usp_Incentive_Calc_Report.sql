CREATE PROCEDURE [dbo].[Beta_usp_Incentive_Calc_Report]    
                --Author                              :               Haresh Kyada    
                --Update date   :               12-09-2019    
                --Description      :               Get Incentive Calc Report details...................    
                --Parameters     :               Exec [Beta_usp_Incentive_Calc_Report]  1,1,2025,2025,1851,2219,1    
    
                --Updated By : Sweta Rana    
                -- 11/2/2020    
                --Update Using Client Markup    
/*          
| Sr. No. | Changed By     | Changed Date | Description  
| 1       | Deepali P / Vaibhavi Raval | 05-Jun-2025  | Fix the condition for Hardship bonus that was not appearing since April 2025  
*/  
                --DECLARE               
@Quarter INT= NULL     
,@QuarterEnd INT= NULL     
,@Year INT= NULL     
,@YearEnd INT=NULL    
,@UserID INT = 0    
,@LoggedInUserID INT= 0 ----347    
,@CompanyID TINYINT = 1    
AS    
BEGIN    
                BEGIN TRY    
       SET NOCOUNT ON;    
    
                           DECLARE @Today DATE,    
                                                @MonthsBack INT;    
                                SET @Today = GETDATE();    
                                SET @MonthsBack = 3;    
    
    
                                DECLARE @LoggedInRole int =0    
                                --if start date or end date is not given get current quarter data     
                                IF @Quarter IS NULL     
                                                BEGIN    
                                                                SET @Quarter = DATEPART(QUARTER,GETDATE())    
                                                END    
                                IF(@QuarterEnd IS NULL)    
                                                BEGIN    
                                                                SET @QuarterEnd=NULL    
                                                END    
                                IF @Year IS NULL    
                                                BEGIN    
                                                                SET @Year = DATEPART(YEAR,GETDATE())    
                                                END    
                                IF @YearEnd IS NULL    
                                                BEGIN    
                                                                SET @YearEnd = DATEPART(YEAR,GETDATE())    
                                                END    
                                    
                                    
                                IF OBJECT_ID('tempdb..#tblUserID')IS NOT NULL    
                                                BEGIN    
                                                                DROP TABLE #tblUserID    
                                                END    
                                IF OBJECT_ID('tempdb..#Rehires')IS NOT NULL    
                                                BEGIN    
                                                                DROP TABLE #Rehires    
                                                END    
                ---DROP TABLE #Rehires                    
                                SELECT ROW_NUMBER() OVER (    
                                                                  PARTITION BY s.CandidateID    
                                                                  ORDER BY OATXN.OfferAcceptedID DESC) RowNum,    
                                                                OATXN.OfferAcceptedID,epsd.EmploymentProjectStatusMasterID,s.CandidateID, ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate)as Enddate    
                                                                into #Rehires     
                                                                FROM SingleSelection SS WITH (NOLOCK)    
                                                                                INNER JOIN Selection S WITH (NOLOCK)     
                                                                                                ON S.SelectionID = SS.SelectionID    
                                                                                INNER JOIN MultipleSelection MS WITH (NOLOCK)     
                                    ON MS.SelectionID = SS.SelectionID    
                                                                                                                AND Ms.ActionTaken=7     
                                                                                INNER JOIN OfferAcceptedTXN OATXN WITH (NOLOCK)     
                                                                                                ON OATXN.MultipleSelectionID = MS.MultipleSelectionID    
                                                                                INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)     
                                                                                                ON OAM.OfferAcceptedID = OATXN.OfferAcceptedID    
                                                                                INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK)     
                                                                                                ON EOAT.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID    
                                                                                INNER JOIN EmploymentOfferAcceptedTXN eOtxn WITH(NOLOCK)    
                                                                                                ON eOtxn.OfferAcceptedTXNID=EOAT.OfferAcceptedTXNID    
                                                                                LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)    
                                                                                                ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID      
                                                    
                                                                                LEFT OUTER JOIN (    
                                                                                                SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate    
                                                                                                FROM EmploymentEnd ED WITH(NOLOCK)     
                                                                                                                WHERE ModifiedDate = (SELECT MAX(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)    
                                                                                                                                WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)    
                                                                                                                                GROUP BY ED.EmploymentOATXNID     
                                                                                                                ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
                                                                                                WHERE EPSD.EmploymentProjectStatusMasterID IN (2,3,4,5,6,7,8,9)     
    
    
    
    
                                CREATE TABLE #tblUserID(UserID INT,RoleID INT)    
                                SELECT TOP 1 @LoggedInRole=RoleID FROM UserRoles WITH(NOLOCK) WHERE RoleID in(1,5,6,17)    
                                                AND UserID=@LoggedInUserID                                     
                                                    
                                IF(@UserID=0 OR @UserID IS NULL)    
                                                                BEGIN    
                                                                                WITH UserReporting AS (    
                                   SELECT ReportAuthorityID, UserID, ParentUserID    
                                                                                                FROM UserReportAuthority WITH (NOLOCK)     
                                                                                                                WHERE ParentUserID = @LoggedInUserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate    
                                                                                                UNION ALL    
                                                                                                                SELECT m.ReportAuthorityID, m.UserID, m.ParentUserID    
                                                                                                                FROM UserReportAuthority m WITH (NOLOCK)     
                                                                                                                JOIN UserReporting ON m.ParentUserID = UserReporting.UserID    
                                                                                                )    
                                                                                                INSERT INTO #tblUserID    
                                                                                                Select UserID,RoleID FROM    
                                                                                                (SELECT UR.UserID,um.RoleID    
                                                                                                                FROM UserReporting UR WITH (NOLOCK)     
                                                                                                                inner join UserMaster UM ON um.UserID=UR.UserID    
                                                                                                UNION     
                                                                                                                select @LoggedInUserID,@LoggedInRole)m    
                                                                END    
                                                ELSE IF @LoggedInRole NOT IN(1,5,6,17)    
                                                                BEGIN    
                                                                                INSERT INTO #tblUserID    
                                                                                SELECT um.UserID,um.RoleID    
                                                                                                FROM UserMaster UM WITH (NOLOCK) WHERE um.UserID=@UserID    
                                                                END    
                                                    
                                                ;WITH OfferData as (SELECT SS.SelectionID    
                                                                ,UMTR.RoleID as TRRoleID    
                                                                ,susr.UserId  as TRUserID    
                                                                ,UMSA.RoleID AS SARoleID    
                                                                ,SAUser.UserID as SAUserID    
                                                                ,Ms.CreationDate    
                                                                ,DATEDIFF(DD, newoffer.OfferAcceptedStartDate, CASE WHEN newoffer.OfferAcceptedEndDate < GETDATE() THEN newoffer.OfferAcceptedEndDate ELSE  GETDATE() END) as WorkingDays    
                                                                ,newoffer.OfferAcceptedStartDate    
                                                                ,newoffer.OfferAcceptedEndDate    
    
                                                                  
                                                                ,ActualBillRate= CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RM.RequirementID,CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.BillRate    
                    ELSE    
                    EMP.BillRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.BillRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.BillRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.BillRate/39.50    
                  ELSE EMP.BillRate    
                  END  ))    
    
    
                                                                ,ActualPayRate=CONVERT(DECIMAL(10,2),(CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.PayRate    
                    ELSE    
                    EMP.PayRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.PayRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.PayRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.PayRate/39.50    
                  ELSE EMP.PayRate    
                  END * (CASE WHEN newoffer.ContractTypeID=2 THEN 1 ELSE 1.17 END )) )    
    
                                                                   
                                                                ,Margins=( CONVERT(DECIMAL(10,2), dbo.ApplyMarkupOnRate(RM.RequirementID,     
                 --EMP.BillRate    
                 CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.BillRate    
                    ELSE    
                    EMP.BillRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.BillRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.BillRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.BillRate/39.50    
                  ELSE EMP.BillRate    
                  END      
                 ))) - CONVERT(DECIMAL(10,2),(     
                   CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.PayRate    
                    ELSE    
                    EMP.PayRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.PayRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.PayRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.PayRate/39.50    
                  ELSE EMP.PayRate    
                  END     
                     
                     
                     
                 * (CASE WHEN newoffer.ContractTypeID=2 THEN 1 ELSE 1.17 END )) )    
                                                                    
    
                                                                    
                                                                    
                                                                ,BillRateFromClient = CONVERT(DECIMAL(10,2), CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.BillRate    
                    ELSE    
                    EMP.BillRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.BillRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.BillRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.BillRate/39.50    
                  ELSE EMP.BillRate    
                  END  )    
                                                                ,PayRateToCandidate = CONVERT(DECIMAL(10,2), CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.PayRate    
                    ELSE    
                    EMP.PayRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.PayRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.PayRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.PayRate/39.50    
                  ELSE EMP.PayRate    
                  END )    
                                                                ,GPM=CASE WHEN CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.BillRate    
                    ELSE    
                    EMP.BillRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.BillRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.BillRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.BillRate/39.50    
                  ELSE EMP.BillRate    
                  END      
                     > 0 THEN     
                   Convert(decimal(8,2),((dbo.ApplyMarkupOnRate(RM.RequirementID,EMP.BillRate)-    
                   (CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.PayRate    
                    ELSE    
                    EMP.PayRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.PayRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.PayRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.PayRate/39.50    
                  ELSE EMP.PayRate    
                  END * (CASE WHEN newoffer.ContractTypeID=2 THEN 1 ELSE 1.17 END ))) / CASE WHEN Convert(decimal(8,2),CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.BillRate    
                    ELSE    
                    EMP.BillRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.BillRate/158    
                  WHEN  EMP.PayRateTypeID=3 THEN  EMP.BillRate/79    
                  WHEN  EMP.PayRateTypeID=2 THEN  EMP.BillRate/39.50    
                  ELSE EMP.BillRate    
                  END  ) = 0 THEN 1 ELSE  Convert(decimal(8,2),CASE WHEN EMP.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    EMP.BillRate    
                    ELSE    
                    EMP.BillRate/1896     
                   END    
                  WHEN EMP.PayRateTypeID=4 THEN  EMP.BillRate/158    
                  WHEN EMP.PayRateTypeID=3 THEN  EMP.BillRate/79    
                  WHEN EMP.PayRateTypeID=2 THEN  EMP.BillRate/39.50    
                  ELSE EMP.BillRate    
                  END  ) END)*100)    
                  ELSE    
                   0    
                  END    
    
                                                                  ,CurrentWorking= CASE WHEN newoffer.OfferAcceptedStartDate <= GETDATE()     
                                                                                                                AND ((EPSM.EmploymentProjectStatusMasterID IN (1) AND datediff(DD, newoffer.OfferAcceptedStartDate, getdate()) >= 30)    
                                                                                                                OR (EPSM.EmploymentProjectStatusMasterID NOT IN (1) AND datediff(DD, newoffer.OfferAcceptedStartDate, newoffer.OfferAcceptedEndDate) >= 30))  
  
                                                                                                  THEN     
                                                                                                                                                  1    
                                                                                                                                  ELSE 0    
                                                                                                                                  END         
                                   
                                                                ,S.CandidateID    
                                                                ,CandidateName=Concat(CM.FirstName,' ' ,CM.LastName)    
                                                                ,CLM.ClientName    
                                                                ,RM.RequirementID    
                                                                ,RM.RequirementCode    
                                                                ,JTM.JobTitleText                                                                           
                                                                ,CASE WHEN Rehires.enddate > DATEADD(MONTH, -@MonthsBack,newoffer.OfferAcceptedStartDate) THEN 1 ELSE 0 END as Rehired    
                                                FROM SingleSelection SS WITH (NOLOCK)    
                                                INNER JOIN Selection S WITH (NOLOCK)     
                                                                ON S.SelectionID = SS.SelectionID    
                                                INNER JOIN MultipleSelection MS WITH (NOLOCK)     
                                                                ON MS.SelectionID = SS.SelectionID    
                                                                                AND Ms.ActionTaken=7     
                                                LEFT JOIN MultipleSelection subUser WITH(NOLOCK)    
                                                                ON subUser.SelectionID=S.SelectionID AND subUser.ActionTaken=3--recruiter    
                                                LEFT JOIN SubmissionTXN sTxn WITH(NOLOCK)    
                                                                ON sTxn.MultipleSelectionID=subUser.MultipleSelectionID    
                                                LEFT JOIN SubmissionByUser susr WITH(NOLOCK)    
                                                                ON susr.SubmissionID=sTxn.SubmissionID    
                                                LEFT JOIN UserMaster UMTR WITH(NOLOCK)    
                                                                ON UMTR.UserID=susr.UserID --AND UMTR.IsActive=1       
                                                LEFT JOIN MultipleSelection SAUser WITH(NOLOCK)    
                                                                ON SAUser.SelectionID=S.SelectionID AND SAUser.ActionTaken=1 --Search Associates                    
                                                LEFT JOIN UserMaster UMSA WITH(NOLOCK)     
                                                                ON UMSA.UserID=SAUser.UserID             --AND UMSA.IsActive=1                    
                                                --FOR OFFER ACCEPTED    
                                                INNER JOIN OfferAcceptedTXN OATXN WITH (NOLOCK)     
                                                                ON OATXN.MultipleSelectionID = MS.MultipleSelectionID    
                                                INNER JOIN OfferAcceptedMaster newoffer WITH (NOLOCK)     
                                                                ON newoffer.OfferAcceptedID = OATXN.OfferAcceptedID    
    
                                                INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK)     
                                                                ON EOAT.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID    
                                                    
                                                LEFT  JOIN Employment EMP WITH (NOLOCK)  ON EMP.EmploymentOATXNID=EOAT.EmploymentOATXNID    
    
            LEFT JOIN ContractTypeMaster CTM WITH (NOLOCK)      
                ON CTM.ContractTypeID= newoffer.ContractTypeID    
    
                                                INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK)     
                                            ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID    
                                                INNER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK)     
                                                                ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID    
                                                INNER JOIN HiringStatusMaster HSM WITH (NOLOCK)     
                                                                ON HSM.HiringStatusID = newoffer.HiringStatusID    
                                                LEFT JOIN Employment ED WITH(NOLOCK)    
                                                                ON ED.EmploymentOATXNID = EOAT.EmploymentOATXNID                                                                                             
                                                --RELATIVE DATA    
                                                LEFT JOIN ActionMaster AM WITH (NOLOCK)     
                                                                ON AM.ActionID = MS.ActionTaken    
                                                LEFT JOIN CandidateMaster CM WITH (NOLOCK)     
                                                                ON CM.CandidateID = S.CandidateID    
                                                LEFT JOIN RequirementMaster RM WITH (NOLOCK)     
                                                                ON RM.RequirementID = S.RequirementID    
                                                LEFT JOIN ClientMaster CLM WITH (NOLOCK)     
                                                                ON CLM.ClientID = RM.ClientID    
                                                LEFT JOIN JobTitleMaster JTM WITH (NOLOCK)     
                                                                ON JTM.JobTitleID = RM.JobTitleID    
                                                LEFT JOIN #Rehires Rehires on Rehires.CandidateID=s.CandidateID and Rehires.RowNum=2    
                                                                  AND Rehires.Enddate BETWEEN  DATEADD(MONTH,-3,ED.EmploymentStartDate) and ED.EmploymentStartDate    
                                                WHERE    
                                                                DATEPART(QUARTER,newoffer.OfferAcceptedStartDate) between  @Quarter and @QuarterEnd    
                                                                AND DATEPART(YEAR,newoffer.OfferAcceptedStartDate) between  @Year AND @YearEnd    
                                                                AND ss.ActionID in(7)    
                                                                AND newoffer.HiringStatusID=2    
                                                                AND Ms.CompanyID=@CompanyID    
                                                )    
                                ,finalData AS (    
                                                SELECT SelectionID    
                                                                ,SARoleID AS RoleID    
                                                                ,SAUserID AS UserID    
                                                                ,CreationDate    
                                                                ,CurrentWorking    
                                                                ,ActualBillRate    
                                                                ,ActualPayRate    
                                                                ,Margins    
                                                                ,GPM    
                                                                ,WorkingDays    
                                                                ,OfferAcceptedStartDate    
                                                                ,OfferAcceptedEndDate    
                                                                ,BillRateFromClient    
                                                                ,PayRateToCandidate    
                                                                ,CandidateID    
                                                                ,CandidateName    
                                                                ,ClientName    
                                                                ,RequirementID    
                                                                ,RequirementCode    
                                                                ,JobTitleText    
                                                                ,Rehired    
                                                FROM OfferData aa WHERE SARoleID in(10,32,31,37)    
                                                UNION ALL    
                                                SELECT SelectionID    
                                                                ,Roles.RoleID AS RoleID    
                                                                ,TRUserID AS UserID    
                                                                ,CreationDate    
                                                                ,CurrentWorking    
                                                                ,ActualBillRate    
                                                                ,ActualPayRate    
                                                                ,Margins    
                                                                ,GPM    
                                                                ,WorkingDays    
                                                                ,OfferAcceptedStartDate    
                                                                ,OfferAcceptedEndDate    
                                                                ,BillRateFromClient    
                                                                ,PayRateToCandidate    
                                                                ,CandidateID    
                                                                ,CandidateName    
                                                                ,ClientName    
                                                                ,RequirementID    
                                                                ,RequirementCode    
                                                                ,JobTitleText          
                                                                ,Rehired    
                                                FROM OfferData aa      
             INNER JOIN (SELECT UserID,min(UR.roleID) as RoleID FROM UserRoles UR WITH(NOLOCK)     
             WHERE UR.RoleID in (8,13,36,35,14)    
             GROUP BY UR.UserID    
             )Roles ON Roles.UserID=aa.TRUserID    
            --where TRRoleID in(8,13,36,35,14)                                                         
                                                )    
                                    
                                select     
                                                um.UserID    
                                                ,um.DisplayUserName AS  UserName    
                                                ,um.UserID    
                                                ,UM.RoleID    
                                                ,aa.SelectionID    
                                                ,CurrentWorking    
                                                ,ActualBillRate    
                                                ,ActualPayRate    
                                                ,Margins=CONVERT(DECIMAL(10,2),Margins)    
                                                ,GPM    
                                                ,WorkingDays    
                                                ,OfferAcceptedStartDate    
                                                ,OfferAcceptedEndDate    
                                         ,BillRateFromClient    
                                                ,PayRateToCandidate    
                                                ,aa.CreationDate    
                                                    
                                                ,IsPaid=ISNULL(icTxn.IsPaid,0)    
                                                ,icTxn.IsApproved    
                                                ,ProposedAmount=CASE WHEN CurrentWorking=1 THEN  ISNULL(IC.ProposedAmount,0) ELSE 0 END    
                                                ,IC.IncentiveConfigID    
                                                ,UnpaidIncentive=CASE WHEN (DATEADD(MONTH,8, TUAF.UserActiveFromDate)>GETDATE()    
                                                                                AND DATEADD(MONTH, 6, TUAF.UserActiveFromDate)<=GETDATE())    
                                                                                THEN 1     
                                                                ELSE 0 END    
                                                ,aa.CandidateID    
                                                ,aa.CandidateName    
                                                ,aa.ClientName    
                                                ,aa.RequirementID    
                                                ,aa.RequirementCode    
                                                ,aa.JobTitleText    
                                                ,Count(1)Over() TotalCount    
                                                ,CAST(ISNULL(Rehired,0) AS INT) AS Rehired    
                                                FROM UserMaster UM WITH(NOLOCK)    
                                                left JOIN finalData aa WITH(NOLOCK)    
                                                                ON aa.UserID=UM.UserID    
                                                LEFT JOIN IncentiveConfigMaster IC WITH(NOLOCK)    
                                                                ON Quarters =  @Quarter ---DATEPART(QUARTER, CreationDate)    
                                                                                AND Years = @Year -----DATEPART(YEAR, CreationDate)    
                                                                AND IC.RoleID = aa.RoleID    
                                                                AND ((IC.ConditionID = 1 AND IC.IncentiveTypeID=CASE WHEN Rehired=1 THEN 4 ELSE  2 END AND AA.Margins>0 AND AA.Margins < IC.MarginMin)    
                                                                OR (IC.ConditionID = 2 AND IC.IncentiveTypeID=CASE WHEN Rehired=1 THEN 4 ELSE  2 END AND (AA.Margins >= IC.MarginMin and AA.Margins <= IC.MarginMax))    
                                                                OR (IC.ConditionID = 3 AND IC.IncentiveTypeID=CASE WHEN Rehired=1 THEN 4 ELSE  2 END AND AA.Margins >= IC.MarginMin))    
                                                LEFT JOIN IncentiveConfirmationTxn icTxn WITH(NOLOCK)    
                                                                ON aa.SelectionID=icTxn.SelectionID    
                                                LEFT JOIN (SELECT UserID,MAX(UserActiveFromDate) AS UserActiveFromDate     
                                                                FROM UserActiveFrom WITH (NOLOCK) GROUP BY UserID    
                                                                )AS TUAF ON TUAF.UserID=aa.UserID         
                                                    
            INNER JOIN (SELECT UserID,min(UR.roleID) as RoleID FROM UserRoles UR WITH(NOLOCK)     
             WHERE UR.RoleID in (10,32,31,36,37,8,13,35,14)    
             GROUP BY UR.UserID    
             )Roles ON Roles.UserID=UM.UserID    
    
                                                WHERE ((@LoggedInRole NOT IN(1,5,6,17) AND um.UserID IN( SELECT UserID FROM #tblUserID))    
                                    or(@LoggedInRole  IN(1,5,6,17) AND 1=1))    
                                                AND UM.UserID = CASE     
                                                                                WHEN @UserID > 0    
                                                                                                THEN @UserID    
                                                                                ELSE UM.UserID    
                                                                                END     
                                                --AND UM.RoleID IN(10,32,31,36,37,8,13,35,14)    
            AND UM.RoleID NOT IN (2,33,34)    
                                                AND ((UM.IsActive=1 and 1=1)     
                                                                                OR     
      (UM.IsActive = 0 and ProposedAmount > 0 ))    
                                                AND um.CompanyID=@CompanyID    
                                                ORDER BY UM.RoleID     
    
                                                    
    
CREATE TABLE #Hardship    
                                (    
                                                UserID INT,     
                                                RoleID int,                                               
                                                PriorityCount INT,     
                                                CallCount INT,     
                                                SubmissionCount INT,     
                                                InterviewCount int,    
                                                GPM DECIMAL(8,2),                                            
                                                ShortlistCount INT,      
                                                Months INT,     
                                                Quarters INT,    
                                                Years INT    
                                )     
    
    
                    
                select um.UserID                                                 
                                                ,CallSetBy    
                                                ,Calls                                          
                                                ,Submission    
                                                ,Shortlisted    
                                                ,Interview                               
                                                ,Months    
                                                ,Quarters    
                                                ,Years        
                                into #tmpSA from UserMaster UM WITH(NOLOCK)    
                                LEFT JOIN (    
                   SELECT     
                                                                x.UserID    
                                                                ,Months=DATEPART(MONTH,x.ActionTakenDate)     
                                                                ,Quarters=DATEPART(QUARTER,x.ActionTakenDate)    
                                                                ,Years=DATEPART(YEAR,x.ActionTakenDate)    
                                                                ,CallSetBy=sum(x.TotalCallsSetBySA)    
                                                                ,Calls=sum(x.CallsMadeByTRTL)                                    
                                                                ,Submission=sum(x.Submission)    
                                                                ,Shortlisted=sum(x.Shortlisted)    
                                                                ,Interview=sum(x.Interview)                                                                                                                          
                 FROM Selection s  WITH (NOLOCK)    
                INNER JOIN (                                    SELECT     
                                                mf.UserID               
                                                ,mf.SelectionID     
                                                ,mf.ActionTakenDate         
                                                ,TotalCallsSetBySA =(    
                                                                                                                SELECT COUNT(SubS.PriorityID)    
                                                                                                                                FROM Selection SubS WITH (NOLOCK)                                                                                              
 
                           
                                                                                                                WHERE SubS.PriorityID = 1    
                                                          AND SubS.CandidateID = S.CandidateID    
                                                                                                                                AND SubS.RequirementID = S.RequirementID    
                                                                                                )    
                                                ,CallsMadeByTRTL =(    
                                                                                                SELECT COUNT(DISTINCT cct.CandidateID)    
                                                                                                                                FROM CandidateCallConversationTxn cct WITH (NOLOCK)    
                                                                                                                                                INNER JOIN Selection SubS WITH (NOLOCK)     
                                                                                                                                                                ON SubS.CandidateID=cct.CandidateID    
                                                                                                                                                                                AND SubS.RequirementID=cct.RequirementID    
                                                                                                                                WHERE SubS.PriorityID = 1    
                                                                                                                                                AND SubS.RequirementID =S.RequirementID    
                                                                                                                                                AND SubS.CandidateID=S.CandidateID       
                                                                                                )    
                                                ,Submission=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)     
                                                                                                                                INNER JOIN SubmissionTXN stxn WITH (NOLOCK)     
                                                                                                                                                ON ms.MultipleSelectionID = stxn.MultipleSelectionID     
                                                                                                                                INNER JOIN SubmissionMaster subm WITH (NOLOCK)     
                                                                                                                                                ON stxn.SubmissionID = subm.SubmissionID    
                                                                                                WHERE ms.MultipleSelectionID=mf.MultipleSelectionID     
                               AND ms.ActionTaken=3 AND subm.SubmissionStatus=2    
                                                                                                )    
                                                ,Shortlisted=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE ms.MultipleSelectionID=mf.MultipleSelectionID     
                                                                                and ms.ActionTaken=4 )    
                                                ,Interview=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID     
                                                                                and ms.ActionTaken=5 )                                    
                                FROM Selection s WITH (NOLOCK)     
                                                INNER JOIN MultipleSelection ms  WITH (NOLOCK) ON ms.SelectionID=s.SelectionID    
                                                INNER JOIN (    
                                                                SELECT msmax.MultipleSelectionID,     
                                                                    ms.SelectionID,    
                                                                    ms.UserID,    
                                                                    msmax.ActionTakenDate,    
                                                                    msmax.ActionTaken    
                                                                    FROM MultipleSelection MS WITH(nolock)    
                                                                                    INNER JOIN Selection s WITH(nolock) on s.SelectionID=ms.SelectionID    
                                                                                    INNER JOIN (    
                                                                                                    SELECT SelectionID=MAX(selectionID)    
                                                                                                    ,MultipleSelectionID=MAX(MSmax.MultipleSelectionID)    
                                                                                                    ,ActionTakenDate=MAX(ActionTakenDate)    
                                                                                                    ,ActionTaken=MAX(MSmax.ActionTaken)    
                                                                                                                    From MultipleSelection MSmax WITH(NOLOCK)    
                                                                                                                    INNER Join(    
                                                                                                                                                        SELECT ROW_NUMBER() OVER(Partition by Selectionid order by  MSmax1.ActionTaken desc) RN,     
                                                                                                                                                                        MultipleSelectionID, MSmax1.ActionTaken    
                                                                                                                                                                                    From MultipleSelection MSmax1 WITH(NOLOCK)    
                                                                                                                                                                                                    WHERE     
                                                                                                                                                                                                    DATEPART(QUARTER,MSmax1.ActionTakenDate) between @Quarter AND @QuarterEnd    
                                                                              AND DATEPART(YEAR,MSmax1.ActionTakenDate) between @Year AND  
 @YearEnd                                                                                                                                                                                                                                                      
  
          
                                                                                                                                                                                                    ) X1    
                                                                                                                                                                        ON X1.MultipleSelectionID = MSmax.MultipleSelectionID and X1.RN = 1    
                                                                                                                                    WHERE     
                                                                                                                   DATEPART(QUARTER,MSmax.ActionTakenDate) between @Quarter AND @QuarterEnd    
                                                                                                                                    AND DATEPART(YEAR,MSmax.ActionTakenDate) between @Year AND @YearEnd    
                                                                                                    GROUP BY SelectionID    
                                                                                    )msmax ON msmax.SelectionID=ms.SelectionID    
                                                                                    INNER JOIN UserMaster USM WITH(NOLOCK) ON MS.UserID = USM.UserID    
                                                                                    WHERE Ms.CompanyID=@CompanyID    
                                                                                                    AND RoleID IN(10,31,32,37)                                                                                                                                 
  
                            
                                                                                                    AND ((@UserID = 0 AND 1 = 1) OR (@UserID > 0 AND MS.UserID = @UserID))    
                                                                                                    AND ms.ActionTaken=1    
                                                                                                    AND ((@LoggedInRole NOT IN(1,5,6,17) AND ms.UserID IN( SELECT UserID FROM #tblUserID))    
                                                                                                                                        or(@LoggedInRole  IN(1,5,6,17) AND 1=1))    
                                                                                                    AND ms.UserID = CASE     
                                                                                                                                    WHEN @UserID > 0    
                                                                                                                                                    THEN @UserID    
                                                                                                                                    ELSE ms.UserID    
                                                                                                                                    END     
                                                                                                                                                                    
                                                                )mf on mf.MultipleSelectionID=ms.MultipleSelectionID                      
                                                )x on  x.SelectionID=s.SelectionID    
                                                            inner join UserMaster um  WITH(NOLOCK)    
                                                                                                on um.UserID=x.UserID    
                                                                                inner join LocationMaster LM WITH(NOLOCK)     
                                                                                                ON LM.LocationID = um.LocationID    
                                                                GROUP BY x.UserID,um.DisplayUserName    
                                                                ,DATEPART(MONTH,x.ActionTakenDate)     
                                                                ,DATEPART(QUARTER,x.ActionTakenDate)    
                                                                ,DATEPART(YEAR,x.ActionTakenDate)    
    
                                                                )users on users.UserID=um.UserID    
          WHERE  RoleID IN(10,31,32,37)    
                                                                and ((@LoggedInRole NOT IN(1,5,6,17) AND um.UserID IN( SELECT UserID FROM #tblUserID))    
                                                                                  or(@LoggedInRole  IN(1,5,6,17) AND 1=1))    
                                                AND UM.UserID = CASE     
                                                                                WHEN @UserID > 0    
                                                                                                THEN @UserID    
                                                                                ELSE UM.UserID    
                                                                                END     
    
    
    
    
;with SAGPM as (    
SELECT MS.UserID    
                                                ,ss.SelectionID    
                                                ,CASE WHEN ss.PriorityID not in (4,5) THEN 1 ELSE NULL END PriorityCount    
                                                ,CASE WHEN  CallConfirm.CallCount > 0 THEN 1 ELSE null END AS CallCount    
                                                    ,GPM=CASE WHEN OAM.HiringStatusID=2 THEN     
                                                                    Convert(decimal(8,2),(( dbo.ApplyMarkupOnRate(RM.RequirementID,    
                 CASE WHEN e.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    e.BillRate    
                    ELSE    
                    e.BillRate/1896     
                   END    
                  WHEN e.PayRateTypeID=4 THEN  e.BillRate/158    
                  WHEN  e.PayRateTypeID=3 THEN  e.BillRate/79    
                  WHEN  e.PayRateTypeID=2 THEN  e.BillRate/39.50    
                  ELSE e.BillRate    
                  END  )-(    
                  CASE WHEN e.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    e.PayRate    
                    ELSE    
                    e.PayRate/1896     
                   END    
                  WHEN e.PayRateTypeID=4 THEN  e.PayRate/158    
                  WHEN  e.PayRateTypeID=3 THEN  e.PayRate/79    
                  WHEN  e.PayRateTypeID=2 THEN  e.PayRate/39.50    
                  ELSE e.PayRate END    
                    * (CASE WHEN OAM.ContractTypeID=2 THEN 1 ELSE 1.17 END ))))) ELSE 0 END    
                                                    
                                                    
                                                    
                                                ,Months=DATEPART(MONTH,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))      
                                                ,Quarters=DATEPART(QUARTER,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))      
                                                ,Years=DATEPART(YEAR,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))     
                                FROM MultipleSelection MS WITh(NOLOCK)    
                                inner join Selection SS WITh(NOLOCK)     
                                                ON SS.SelectionID=Ms.SelectionID    
                                Inner join RequirementMaster RM WITH(NOLOCK)     
                                                ON RM.RequirementID=SS.RequirementID    
                                inner join UserMaster UM WITh(NOLOCK)     
                                                on um.UserID=ms.UserID                                 
                                LEFT JOIN MultipleSelection MSOffer WITh(NOLOCK)     
                                                ON MSOffer.SelectionID=ss.SelectionID AND MSOffer.ActionTaken=7    
                                left join OfferAcceptedTXN oTax WITh(NOLOCK)     
                                                on oTax.MultipleSelectionID=MSOffer.MultipleSelectionID    
                                left join OfferAcceptedMaster OAM WITh(NOLOCK)     
                          on OAM.OfferAcceptedID=oTax.OfferAcceptedID AND OAM.HiringStatusID=2     
                                                LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = oTax.OfferAcceptedTXNID    
                                LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID    
                                LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID                                          
                                LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID    
        LEFT JOIN ContractTypeMaster CTM WITH (NOLOCK)      
                ON CTM.ContractTypeID= OAM.ContractTypeID    
                                left join (    
                                                SELECT CandidateID,RequirementID,COUNT(0) AS CallCount FROM CandidateCallConversationTxn    
                                                WHERE DATEPART(QUARTER,CandidateCallConversationDate) BETWEEN @Quarter AND @QuarterEnd    
                                                                AND DATEPART(YEAR,CandidateCallConversationDate) BETWEEN @Year AND @YearEnd    
                                                GROUP BY CandidateID,RequirementID    
                                ) AS CallConfirm on CallConfirm.CandidateID=ss.CandidateID and CallConfirm.RequirementID=ss.RequirementID    
                                WHERE Ms.ActionTaken=1    
                                AND DATEPART(QUARTER,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) between @Quarter AND @QuarterEnd    
                                AND DATEPART(YEAR,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) between @Year AND @YearEnd    
                                AND UM.RoleID IN(10,30,31,37)    
                                and ((@LoggedInRole NOT IN(1,5,6,17) AND um.UserID IN( SELECT UserID FROM #tblUserID))    
                                                                                  or(@LoggedInRole  IN(1,5,6,17) AND 1=1))    
                                                AND UM.UserID = CASE     
                                                                                WHEN @UserID > 0    
                                                                                                THEN @UserID    
                                                                                ELSE UM.UserID    
                                                                                END     
)    
                    
                INSERT INTO #Hardship(UserID    
                                ,RoleID    
                                ,Months    
                                ,Quarters    
,Years    
                                ,PriorityCount    
                                ,CallCount    
                                ,GPM    
                                ,SubmissionCount    
                                ,ShortlistCount    
                                ,InterviewCount    
                                )    
                                select um.UserID,ums.RoleID,    
                                um.Months    
                                ,um.Quarters    
                                ,um.Years    
                                ,(select sum(CallSetBy) from #tmpSA sa where sa.UserID=um.UserID and sa.Months=um.Months)    
                                ,(select sum(Calls) from #tmpSA sa where sa.UserID=um.UserID and sa.Months=um.Months)    
                                ,sum(GPM) as GPM           
                                ,(select sum(Submission) from #tmpSA sa where sa.UserID=um.UserID and sa.Months=um.Months)    
                                ,(select sum(Shortlisted) from #tmpSA sa where sa.UserID=um.UserID and sa.Months=um.Months)    
                                ,(select sum(Interview) from #tmpSA sa where sa.UserID=um.UserID and sa.Months=um.Months)                    
                                from SAGPM um     
                                     
                                 inner join UserMaster ums with(nolock) on ums.UserID=um.UserID                             
                                 group by um.Months,um.Quarters,um.Years,um.UserID,ums.RoleID    
    
;with gpmcount as (     
                                                --recruiter and TL     
                                                SELECT UM.UserID    
                                                ,ss.SelectionID    
                                                ,null as PriorityID    
                                                ,CallConfirm.CallCount    
    
                                                         ,GPM=CASE WHEN OAM.HiringStatusID=2 THEN     
                                                                    Convert(decimal(8,2),(( dbo.ApplyMarkupOnRate(RM.RequirementID,    
                 CASE WHEN e.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    e.BillRate    
                    ELSE    
                    e.BillRate/1896     
                   END    
                  WHEN e.PayRateTypeID=4 THEN  e.BillRate/158    
                  WHEN  e.PayRateTypeID=3 THEN  e.BillRate/79    
                  WHEN  e.PayRateTypeID=2 THEN  e.BillRate/39.50    
                  ELSE e.BillRate    
                  END )-(    
                  CASE WHEN e.PayRateTypeID=5 THEN     
                    CASE WHEN CTM.ContractTypeID=7 THEN --permenant     
                    e.PayRate    
                    ELSE    
                    e.PayRate/1896     
                   END    
                  WHEN e.PayRateTypeID=4 THEN  e.PayRate/158    
                  WHEN  e.PayRateTypeID=3 THEN  e.PayRate/79    
                  WHEN  e.PayRateTypeID=2 THEN  e.PayRate/39.50    
                  ELSE e.PayRate END * (CASE WHEN OAM.ContractTypeID=2 THEN 1 ELSE 1.17 END ))))) ELSE 0 END    
                                                    
                                                                                                    
                                                ,Months=DATEPART(MONTH,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))      
                                                ,Quarters=DATEPART(QUARTER,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))      
                                                ,Years=DATEPART(YEAR,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate))     
                                FROM MultipleSelection MS WITH(NOLOCK)    
                                inner join Selection SS WITH(NOLOCK)     
                                                ON SS.SelectionID=Ms.SelectionID    
                                Inner join RequirementMaster RM WITH(NOLOCK)     
                                                ON RM.RequirementID=SS.RequirementID    
                                left join SubmissionTXN ST WITH(NOLOCK)     
                                                on st.MultipleSelectionID=MS.MultipleSelectionID    
                                left join SubmissionMaster SM WITH(NOLOCK)     
                                                on sm.SubmissionID=st.SubmissionID and sm.SubmissionStatus=2    
                                LEFT JOIN SubmissionByUser susr WITH(NOLOCK)    
                                                                ON susr.SubmissionID=ST.SubmissionID    
                                LEFT JOIN UserMaster UM WITH(NOLOCK)    
                                                                ON UM.UserID=susr.UserID --AND UM.IsActive=1                 
    
                                LEFT JOIN MultipleSelection MSShort WITH(NOLOCK)     
                                                ON MSShort.SelectionID=ss.SelectionID AND MSShort.ActionTaken=4    
                                LEFT JOIN ShortlistedMaster ShortM WITH(NOLOCK)     
                                                ON ShortM.MultipleSelectionID=MSShort.MultipleSelectionID --AND ShortM.ShortlistedStatus=2    
                                LEFT JOIN MultipleSelection MSInt WITH(NOLOCK)     
                                                ON MSInt.SelectionID=ss.SelectionID AND MSInt.ActionTaken=5    
                                left join InterviewTXN IT WITH(NOLOCK)     
                                                on IT.MultipleSelectionID=MSInt.MultipleSelectionID    
                                left join InterviewMaster IM WITH(NOLOCK)     
                                                on IM.InterviewID=IT.InterviewID AND IM.InterviewAppeal=2 AND im.InterviewResultID in(3,4)    
                                LEFT JOIN MultipleSelection MSOffer WITH(NOLOCK)     
                                                ON MSOffer.SelectionID=ss.SelectionID AND MSOffer.ActionTaken=7    
                                left join OfferAcceptedTXN oTax WITH(NOLOCK)     
                                                on oTax.MultipleSelectionID=MSOffer.MultipleSelectionID    
                                left join OfferAcceptedMaster OAM WITH(NOLOCK)     
                                                on OAM.OfferAcceptedID=oTax.OfferAcceptedID AND OAM.HiringStatusID=2     
                                LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = oTax.OfferAcceptedTXNID    
                                LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID    
                                LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID                                          
                                LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID    
        LEFT JOIN ContractTypeMaster CTM WITH (NOLOCK)      
                ON CTM.ContractTypeID= OAM.ContractTypeID    
                                left join (    
                                                SELECT CandidateID,RequirementID,COUNT(0) AS CallCount FROM CandidateCallConversationTxn    
                                                WHERE DATEPART(QUARTER,CandidateCallConversationDate) BETWEEN @Quarter AND @QuarterEnd    
                                                                AND DATEPART(YEAR,CandidateCallConversationDate) BETWEEN @Year AND @YearEnd    
                                                GROUP BY CandidateID,RequirementID    
                                ) AS CallConfirm on CallConfirm.CandidateID=ss.CandidateID and CallConfirm.RequirementID=ss.RequirementID    
    
        INNER JOIN (SELECT UserID,min(UR.roleID) as RoleID FROM UserRoles UR WITH(NOLOCK)     
             WHERE UR.RoleID in (8,13,36,35,14)    
             GROUP BY UR.UserID    
             )Roles ON Roles.UserID=UM.UserID    
                                WHERE Ms.ActionTaken=3    
                                AND DATEPART(QUARTER,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) between @Quarter AND @QuarterEnd    
                                AND DATEPART(YEAR,ISNULL(OAM.OfferAcceptedStartDate,ms.ActionTakenDate)) between @Year AND @YearEnd    
                                --AND UM.RoleID IN(8,13,36,35,14)    
                                and ((@LoggedInRole NOT IN(1,5,6,17) AND um.UserID IN( SELECT UserID FROM #tblUserID))    
                                                                                  or(@LoggedInRole  IN(1,5,6,17) AND 1=1))    
                                                AND UM.UserID = CASE     
                                                                                WHEN @UserID > 0    
                                                                                                THEN @UserID    
                                                                                ELSE UM.UserID    
                                                                                END     
                                )    
    
                                 
                                INSERT INTO #Hardship(UserID    
                                ,RoleID    
                                ,Months    
                                ,Quarters    
                                ,Years    
                                ,PriorityCount    
                                ,CallCount    
                                ,GPM    
                                ,SubmissionCount    
                                ,ShortlistCount    
                                ,InterviewCount    
                                )    
                                select um.UserID,ums.RoleID,    
                                Months    
                                ,Quarters    
                                ,Years    
                                ,0    
                                ,sum(CallCount) as CallCount    
                                ,sum(GPM) as GPM                           
                                ,Submission=(select COUNT(MS.SelectionID)AS Counts     
                                                                FROM MultipleSelection MS WITH (NOLOCK)    
                                                INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID    
                                                INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID    
                                                INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                                                LEFT JOIN SubmissionByUser susr WITH(NOLOCK)    
                                                                ON susr.SubmissionID=ST.SubmissionID       
                                                                WHERE ms.UserID = Um.UserID    
                                                                AND DATEPART(MONTH,CAST(MS.ActionTakenDate AS DATE))  = um.Months    
                                                                AND  DATEPART(QUARTER,MS.ActionTakenDate) BETWEEN @Quarter AND @QuarterEnd    
                                                                AND DATEPART(YEAR,MS.ActionTakenDate) BETWEEN @Year AND @YearEnd                                                         
                                                                AND SM.SubmissionStatus = 2    
                                                                AND MS.ActionTaken = 3 )    
    
                                ,Shortlisted = (    
                                SELECT COUNT(MS2.SelectionID)AS Counts    
                                                                                                                                    FROM MultipleSelection MS2 WITH (NOLOCK)    
                                                                                                                                    INNER JOIN Selection SS2 WITH (NOLOCK)     
                                                                                                                                                    ON SS2.SelectionID = MS2.SelectionID    
                                                                                                                                    INNER JOIN multipleselection MSAction WITH(NOLOCK)     
                                                                                                                                                    ON MSAction.ActionTaken=3 AND MSAction.SelectionID=Ms2.SelectionID    
                                                                                                                                    WHERE Ms2.CompanyID=@CompanyID    
                                                                                                                                                    AND  Ms2.ActionTaken = 4    
                                    AND MSAction.UserID = Um.UserID    
                                                                                                                                                    AND DATEPART(MONTH,CAST(MS2.ActionTakenDate AS DATE)) = um.Months    
                                                                                                                                                    AND  DATEPART(QUARTER,MS2.ActionTakenDate) BETWEEN @Quarter AND @QuarterEnd    
                                                                                                                                                    AND DATEPART(YEAR,Ms2.ActionTakenDate) BETWEEN @Year AND @YearEnd    
                                                                                                                                                    AND SS2.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18) 
  
   
                                                                                                                                                GROUP BY MSAction.UserID,  DATEPART(MONTH,CAST(Ms2.ActionTakenDate AS DATE))    
    
                                                                                )                                                  
                                ,Interview = (    
                                                                                            SELECT  COUNT(MS.SelectionID)AS Counts     
                                                                                                 FROM MultipleSelection MS WITH (NOLOCK)    
                                                                                                INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID    
                                                                                                INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID    
                                                                                                INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
                                                                                                INNER JOIN multipleselection MSAction WITH(NOLOCK)     
                                                                                                                                 ON MSAction.ActionTaken=3 AND MSAction.SelectionID=Ms.SelectionID    
                                            INNER JOIN (    
                                                                                                                SELECT ID.InterviewDetailID, ID.InterviewID,     
                                                                                                                                ROW_NUMBER()OVER(Partition by ID.InterviewID Order by ID.InterviewDetailID asc ) srno,     
                                                                                                                                InterviewDateTime    
                                                                                                                                from InterviewDetail ID WITH(NOLOCK)    
                                                                                                                  )IDtl ON IDtl.InterviewID = IM.InterviewID and IDtl.srno = 1    
                                                                                                WHERE Ms.CompanyID=@CompanyID    
                                                                                                                AND DATEPART(QUARTER,IDtl.InterviewDateTime) BETWEEN @Quarter AND @QuarterEnd    
                                                                                                                                    AND DATEPART(YEAR,IDtl.InterviewDateTime) BETWEEN @Year AND @YearEnd    
                                                                                                                AND DATEPART(MONTH,CAST(IDtl.InterviewDateTime AS DATE))  = um.Months    
                                                                                                                AND Ms.ActionTaken = 5    
                                                                                                                AND SS.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)    
                                                                                                                AND MSAction.UserID = UM.UserID    
                                                                                                                GROUP BY MSAction.UserID, DATEPART(MONTH,CAST(IDtl.InterviewDateTime AS DATE))     
                                                                )    
                                                    
                                from gpmcount um     
                                 inner join UserMaster ums with(nolock) on ums.UserID=um.UserID                             
                                 group by Months,Quarters,Years,um.UserID,ums.RoleID    
    
    
                                    
    
                                SELECT um.RoleID, um.UserID    
                                                                ,um.DisplayUserName as UserName    
                                                                ,u.Months    
                                                                ,DateName( month , DateAdd( month , u.Months , -1 )) as MonthNames    
                                                                ,u.Quarters    
                                                                ,u.Years    
                                                                 ,InterviewCount    
                                                                ,ISNULL(u.GPM,0) Margins    
                                                                -- ,SubmissionCount as SubmissionCount     
                                                                 ,ShortlistCount as ShortlistedCount    
                                                                 ,CallCount    
                                                                ,ISNULL(PriorityCount,1) as PriorityID    
                                                                ,CASE     
                                   WHEN Roles.RoleID IN(10,31,32,37) AND u.GPM>=ICM.MarginMin THEN     
                                                                                                CASE WHEN u.InterviewCount >= 5 THEN    
                                                                                                                CASE WHEN SubmissionCount < 40 THEN      
                                                                                                                                CASE WHEN ISNULL(CallCount,1) > ISNULL(PriorityCount,1) * 0.50  THEN    
                                                                                                                                                ICM.ProposedAmount    
                                                                                                                                ELSE     
                                                                                                                                                0                                                                                  
                                                                                                                                END           
                                                                                                                ELSE           
                                 ICM.ProposedAmount                                                                                                       
                                                                                                                END    
                                                                                                ELSE     
                                                                                                                0    
                                                                                                END    
                    --WHEN Roles.RoleID IN(8,13,35,36,14) and @Quarter >= 3 and @Year >= 2024   
     WHEN Roles.RoleID IN(8,13,35,36,14) AND (@Year > 2024 OR (@Year = 2024 AND @Quarter >= 3))  
                     THEN   (SELECT EligibleHSBonusAmount FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months)      
                     WHEN Roles.RoleID IN(8,13,35,36,14) and @Quarter < 3 and @Year <= 2024     
                       AND u.GPM>=ICM.MarginMin THEN      
                                                                                                CASE WHEN u.InterviewCount >= 5 THEN    
                                                                                                                CASE WHEN SubmissionCount < 40 THEN     
                                                                                                                                CASE WHEN SubmissionCount >= 20 AND ShortlistCount>=(SubmissionCount*0.75)  THEN     
                                                                                                                                                ICM.ProposedAmount     
                                                                                                                                ELSE     
                                                                                                                                                0    
                                                                                                                                END    
                                                                                                                ELSE     
                                                                                                                                ICM.ProposedAmount    
                                                                                                                END     
                                                                                       ELSE     
                                                                                                                0    
                                                                                                END    
                                                                END ProposedAmount ,  
                SubmissionGoal =  (SELECT SubmissionGoal FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months) ,   
                SubmissionCount =  (SELECT SubmissionCount FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months) ,   
                Hired =  (SELECT Hired FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months) ,   
                EmploymentStartDate = Getdate(), -- (SELECT StartDate FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months) ,   
                EmploymentEndDate = Getdate(), --(SELECT EndDate FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months),    
                WorkingDays = 0 --(SELECT WorkingDays FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months)    
                --SubmissionGoal = xx.SubmissionGoal, -- (SELECT SubmissionGoal FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months) ,   
                --SubmissionCount =  xx.SubmissionCount, --(SELECT SubmissionCount FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months) ,   
                --Hired = xx.Hired, -- (SELECT Hired FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months) ,   
                --EmploymentStartDate = xx.StartDate, --(SELECT StartDate FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months) ,   
                --EmploymentEndDate = xx.EndDate, -- (SELECT EndDate FROM [dbo].[UDF_GetEligibleHarshipAmount](um.UserID,@Quarter,@QuarterEnd,@Year,@YearEnd) where month =u.Months)    
                --WorkingDays = xx.WorkingDays  
  
                                                from UserMaster UM WITH (NOLOCK)     
    
            INNER JOIN (SELECT UserID,min(UR.roleID) as RoleID FROM UserRoles UR WITH(NOLOCK)     
             WHERE UR.RoleID in (10,31,32,37,8,13,14,35,36)    
             GROUP BY UR.UserID    
             )Roles ON Roles.UserID=UM.UserID    
    
                                                INNER JOIN #Hardship u     
                                                                ON u.UserID=um.UserID    
                                                                --remove this if not work    
                                                LEFT JOIN IncentiveConfigMaster ICM WITH(NOLOCK) ON ICM.RoleID=um.RoleID    
                                                                AND icm.Years=u.Years AND icm.Quarters=u.Quarters AND IncentiveTypeID=3    
                                                                --end of comment    
            --LEFT JOIN  
            --(  
            -- SELECT MONTH   , QUARTER  , YEAR  , TRUserID  ,   
            --  SubmissionCount  , SubmissionGoal   , CurrentWorking   ,EligibleHSBonusAmount  , Hired   , StartDate   , EndDate , WorkingDays  
            --   from [dbo].[UDF_GetEligibleHarshipAmount](0,@Quarter,@QuarterEnd,@Year,@YearEnd)  
            -- )XX  
            --  ON  xx.month =u.Months and um.UserID = xx.TRUserID  
                                                WHERE ((@LoggedInRole NOT IN(1,5,6,17) AND um.UserID IN( SELECT UserID FROM #tblUserID))    
 or(@LoggedInRole  IN(1,5,6,17) AND 1=1))    
             AND UM.UserID = CASE     
                                                                                WHEN @UserID > 0    
                                                                                                THEN @UserID    
                                                                                ELSE UM.UserID    
                                                                                END     
                    --AND UM.RoleID IN(10,31,32,37,8,13,14,35,36)    
                    AND UM.RoleID NOT IN (2,33,34)    
                    AND ((UM.IsActive=1 and 1=1)     
                                                                                OR     
                                                                                (UM.IsActive = 0 and ICM.ProposedAmount > 0 ))    
                                                AND um.CompanyID=@CompanyID    
                                                ORDER BY Um.UserID,u.Years,u.Months    
                                drop table #Hardship    
                                drop table #tmpSA    
                                                    
                                SET NOCOUNT OFF    
                END TRY    
    
                BEGIN CATCH    
                                EXEC uspErrorHandling    
                END CATCH;    
END

GO

