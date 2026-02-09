    
CREATE PROCEDURE [dbo].[Beta_usp_GetAll_OnBoarding_Consultants]       
--===============================================      
-- Author  : Haresh Kyada      
-- Created date: 02/07/2019      
-- Description : List of On Boarding Candidate ...      
-- Parameters : Exec [Beta_usp_GetAll_OnBoarding_Consultants] 1,1,0,0,1, 1341,0,0      
/*      
Exec [Beta_usp_GetAll_OnBoarding_Consultants]       
@OnBoardingFlag=1,       
@ClientAccountTypeID=1,       
@StatusID=0       
,@UserID INT = 0      
,@CompanyID TINYINT=1      
,@LoginUserID INT=1341      
,@PageStart INT = 1                    
,@PageSize INT = 10      
*/      
--  Modify by Sandip Patel. for Records are order by Createddate and ModifyDate as per talk Hareshbhai      
      
--Updated On : 23/7/2020-Sweta Rana       
-- LEFT JOIN TO JobTypeMaster -- Bill rate payrate replace by salary when jobtye is permanent      
--===============================================      
--Updated On : 02/02/2022 -Haresh Kyada      
--added IsEmailSubscribe column for check VM is subscribe for update delivery notification      
      
--Update History :-      
------------------------------------------------------------------------------------------------------      
--SrNo. UpdatedDate           UpdatedBy            Description      
--1.    05-APR-2024        Shailesh Desai    Added DirectorServiceDelivery - CAB ID 10382      
--2. 21-Oct-2024   Hrishikesh Nangare    Added @PageStart and @PageSize parameters         
--3.    20-Jan-2025   Brijesh Dixit       CAB 11220  
--4.	Mar 26 2025			Srishti Gaur	making currency symbol dynamic CABID:10809           
@OnBoardingFlag INT      
,@ClientAccountTypeID INT = 0      
,@StatusID INT=0      
,@UserID INT = 0      
,@CompanyID TINYINT=0      
,@LoginUserID INT=0      
,@PageStart INT = 0                    
,@PageSize INT = 0      
      
AS      
BEGIN      
 BEGIN TRY      
  --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
  SET NOCOUNT ON      
  
  DECLARE @PermissionID INT;        
        
 SELECT @PermissionID = PermissionID        
 FROM UserPermission WITH (NOLOCK)        
 WHERE UserID = @LoginUserID        
   AND PermissionID = (        
   SELECT KeyValue        
   FROM AppConfig WITH (NOLOCK)        
   WHERE KeyText = 'RangamWorks-Groups'        
   );        
        SET @PermissionID = ISNULL(@PermissionID, 0);  

  DECLARE @Inhouse INT =0      
  DECLARE @InHouseClientID INT=110      
  DECLARE @FirstRecord INT;       
        
  IF(@PageSize = 0)      
  BEGIN      
   SELECT @PageSize = COUNT(0)       
   FROM Selection WITH(NOLOCK)       
   WHERE CompanyID = @CompanyID      
  END      
      
    SET @FirstRecord = CASE WHEN @PageStart <= 1 THEN 0                       
  ELSE (@PageStart - 1) * @PageSize                       
    END;      
      
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
  inner join UserPermission UM WITH(NOLOCK)      
  ON UM.PermissionID=P.PermissionID       
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LoginUserID      
      
  DECLARE @HiringStatusID INT      
      
  IF (@OnBoardingFlag = 1 OR @OnBoardingFlag = 2 OR @OnBoardingFlag=3)      
   BEGIN      
    SET @HiringStatusID = 1      
   END      
  ELSE IF (@OnBoardingFlag = 4)      
   BEGIN      
    SET @HiringStatusID =3      
   END         
        
  SELECT ROW_NUMBER() OVER (ORDER BY S.SelectionID) AS RecordNo      
   ,S.SelectionID      
   ,SS.ActionID      
   ,CM.CandidateID      
   ,CM.FirstName      
   ,CM.LastName      
   ,RM.RequirementID      
   ,RM.RequirementCode      
   ,JTM.JobTitleText      
   ,AM.DisplayUserName as 'AccountManager'      
   ,SDM.DisplayUserName AS ServiceDeliveryManager      
   ,BDMUM.DisplayUserName AS BDM      
   ,DSD.DisplayUserName AS DirectorServiceDelivery      
   ,CONVERT(varchar(20),OAM.PayRateToCandidate) as 'PayRateToCandidate'      
   ,CONVERT(varchar(20),OAM.BillRateFromClient) as 'BillRateFromClient'      
   ,CL.ClientName      
   ,CCT.ClientContactName      
   ,CCT.Email as ClientContactEmail         
   ,IsEmailSubscribe=CASE WHEN ISNULL(IsSendRegularUpdatesToVms,0)=0 THEN ISNULL(IsSendRegularUpdatesToVms,0) ELSE IsSendRegularUpdatesToVms END      
   ,OAM.Comment      
   ,OAM.OfferAcceptedStartDate      
   ,OAM.OfferAcceptedEndDate      
   ,OAM.OfferAcceptedID      
   ,OAT.OfferAcceptedTXNID      
   ,Cl.ClientAccountTypeID      
   ,count(1) over() AS TotalCount      
   ,OfferReceivedStartDate  = OAM.CreatedDate      
   ,OBSTxn.OnBoardingStatusID      
   ,OnBoardingStatusDate=OBSTxn.ModifiedDate      
   ,CL.BackGroundCheckUrl      
   ,CL.DrugTestCheckUrl       
   ,UserID=ISNULL(OBET.UserID,holdingOnboard.OnboardingExecutiveID)      
   ,ISNULL(OBETUM.DisplayUserName,holdingOnboard.DisplayUserName) as OnBoardingExecutive      
   ,OBETST.OnBoardingStatusText       
   ,CASE WHEN OBSTxn.OnBoardingStatusID =2 THEN       
     (((DATEDIFF(dd, OAM.CreatedDate, GETDATE()) + 0)      
     -(DATEDIFF(wk, OAM.CreatedDate, GETDATE()) * 2)      
     -(CASE WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)      
     -(CASE WHEN DATENAME(dw, GETDATE()) = 'Saturday' THEN 1 ELSE 0 END))      
     - ISNULL(OnHoldTotalDay,0))      
   WHEN OBSTxn.ModifiedDate IS NOT NULL THEN       
    (((DATEDIFF(dd, OAM.CreatedDate, OBSTxn.ModifiedDate) + 0)      
     -(DATEDIFF(wk, OAM.CreatedDate, OBSTxn.ModifiedDate) * 2)      
     -(CASE WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)      
     -(CASE WHEN DATENAME(dw, OBSTxn.ModifiedDate) = 'Saturday' THEN 1 ELSE 0 END))      
     - ISNULL(OnHoldTotalDay,0))      
     END AS DayToClear ,      
     JT.JobTypeID,      
     RNH.ReasonForNotHiredID,      
     ISNULL(RNH.ReasonForNotHiredText,'') as ReasonForNotHiredText      
     ,ADP.AssociateOID,      
     dbo.udf_UnsubscribeFromSMS(CM.CandidateID) as UnsubscribeFromSMS      
   --,DayToClear=(((DATEDIFF(dd, OAM.CreatedDate, GETDATE()) + 0)      
   --  -(DATEDIFF(wk, OAM.CreatedDate, GETDATE()) * 2)      
   --  -(CASE WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)      
   --  -(CASE WHEN DATENAME(dw, GETDATE()) = 'Saturday' THEN 1 ELSE 0 END))      
   --  - ISNULL(OnHoldTotalDay,0)) 
       ,CMS.CurrencySymbol as CurrencySymbol
  FROM Selection S WITH(NOLOCK)      
   INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID      
   INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID      
   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID      
   INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID      
   LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID      
   LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID      
   LEFT JOIN UserMaster SDM WITH (NOLOCK) ON RUT.SDMID = SDM.UserID      
   LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK) ON RBDM.RequirementID = RM.RequirementID      
   LEFT JOIN UserMaster BDMUM WITH(NOLOCK) ON BDMUM.UserID = RBDM.BDMUserID      
   LEFT JOIN UserMaster DSD WITH (NOLOCK) ON RUT.SDMID = DSD.UserID      
   LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RM.RequirementID = RR.RequirementID      
   INNER JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID      
   INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID      
   LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID      
   LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID      
   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID      
   INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
   INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID 
   	 INNER JOIN CurrencyMaster CMS WITH(NOLOCK) ON CMS.CountryID = RM.CountryID
   LEFT JOIN(      
   SELECT OfferAcceptedID,ISNULL(ModifiedDate,CreatedDate) AS ModifiedDate,OnBoardingStatusID,      
    ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate,CreatedDate) DESC)destrank      
    FROM OnBoardingStatusTxn WITH(NOLOCK)      
   )OBSTxn ON OBSTxn.OfferAcceptedID=OAM.OfferAcceptedID AND OBSTxn.destrank=1      
   --query for subtract onhold days      
   LEFT JOIN      
   (         
    SELECT OnHoldTotalDay=ISNULL(SUM(OnHoldDays.OnHoldDayCnt),0)      
     ,OnHoldDays.OfferAcceptedID      
    FROM ( SELECT OfferAcceptedID      
      ,CreatedDate=CONVERT(VARCHAR, CreatedDate, 110)       
      ,ModifiedDate=CONVERT(VARCHAR, ModifiedDate, 110)      
      ,OnHoldDayCnt=((DATEDIFF(dd, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) + 1)      
         -(DATEDIFF(wk, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) * 2)      
         -(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, CreatedDate, 110)) = 'Sunday' THEN 1 ELSE 0 END)      
         -(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, ModifiedDate, 110)) = 'Saturday' THEN 1 ELSE 0 END))      
     FROM OnBoardingStatusTxn aa      
     WHERE aa.OnBoardingStatusID=4      
     GROUP BY OfferAcceptedID      
      ,CONVERT(VARCHAR, CreatedDate, 110)      
      ,CONVERT(VARCHAR, ModifiedDate, 110)      
     ) OnHoldDays       
    GROUP BY OnHoldDays.OfferAcceptedID      
   )OnHold ON OnHold.OfferAcceptedID=OAM.OfferAcceptedID      
      
   --end of onhold days subtract from dayto clear    
   LEFT JOIN (    
  select ch.clientID ,CH.OnboardingExecutiveID    
  ,Row_Number() over( partition by ClientID order by clientID ASC)RowNum     
  ,DisplayUserName=Rcares.DisplayUserName    
     from ClientHolding CH WITH (NOLOCK)    
  LEFT JOIN UserMaster Rcares WITH (NOLOCK) ON Rcares.UserID= CH.OnboardingExecutiveID      
       
  )holdingOnboard  on holdingOnboard.clientID=RM.ClientID and rownum=1     
       
   LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = OAM.OfferAcceptedID      
   LEFT JOIN  UserMaster OBETUM WITH(NOLOCK) ON  OBETUM.UserID=ISNULL(OBET.UserID,holdingOnboard.OnboardingExecutiveID)      
   LEFT JOIN  OnBoardingStatusMaster OBETST WITH(NOLOCK) ON  OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID      
   LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID      
   LEFT JOIN ReasonForNotHiredMaster RNH WITH(NOLOCK) ON OAM.ReasonForNotHiredID=RNH.ReasonForNotHiredID      
   LEFT JOIN OnboardProcessToAdpTxn ADP WITH(NOLOCK) ON ADP.OfferAcceptedID=OAM.OfferAcceptedID      
  WHERE SS.CompanyID=@CompanyID      
   AND SS.ActionID = 7      
   AND MS.ActionTaken = 7      
   AND HSM.HiringStatusID =@HiringStatusID      
   AND ((@StatusID>0 AND OBSTxn.OnBoardingStatusID=@StatusID) OR (@StatusID=0 AND 1=1))      
--  AND Cl.ClientAccountTypeID=CASE WHEN @ClientAccountTypeID<>0 THEN @ClientAccountTypeID ELSE  Cl.ClientAccountTypeID END       
   AND (((@UserID <> 0 AND ISNULL(OBET.UserID,holdingOnboard.OnboardingExecutiveID) = @UserID)OR (@UserID= 0 AND 1 = 1)))      
   AND ((@OnBoardingFlag in(1,4) AND 1=1)      
    OR (@OnBoardingFlag=3 AND CONVERT(VARCHAR(15), OAM.OfferAcceptedStartDate, 101) <= CONVERT(VARCHAR(15), GETDATE(), 101))      
    OR (@OnBoardingFlag=2 AND CONVERT(VARCHAR(15), OAM.OfferAcceptedStartDate, 101) > CONVERT(VARCHAR(15), GETDATE(), 101)))      
   AND ((@Inhouse>0 AND 1=1)      
       OR( @Inhouse=0 AND       
       (RM.ClientID<>@InHouseClientID      
       OR ISNULL(RM.RequirementID,0)=0      
       OR (RM.RequirementID IN (      
       (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LoginUserID AND a.IsRequirementAssignedActive=1)      
         union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LoginUserID      
         union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LoginUserID)      
       ))))
	 AND (        
        (@PermissionID = 0 AND NOT EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = CM.CandidateID        
              AND cr.CompanyID = CM.CompanyID        
        ))        
	  OR        
			(@PermissionID > 0 AND EXISTS (        
				SELECT 1         
				FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
				WHERE cr.CandidateID = CM.CandidateID        
				  AND cr.CompanyID = CM.CompanyID        
			))        
	  )
  ORDER BY  OAM.CreatedDate desc      
  OFFSET @FirstRecord ROWS                      
  FETCH NEXT @PageSize ROWS ONLY      
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

