CREATE PROCEDURE [dbo].[Beta_Usp_RangamCaresNotHiredAndConcluded]    
/*    
 Author  : Shailesh Desai    
 Created date: 02-FEB-2019    
 Description : Get Employee Not Hired and Concluded List For Rangam Cares.....    
  Parameters : Exec [Beta_Usp_RangamCaresNotHiredAndConcluded] 2,'2024-01-01','2025-02-06',1    
           
*/    
 --Declare    
  @FilterBy  INT = 0    -- 1 for Not Hired employee , 2 for Concluded.    
 ,@StartDate  DATETIME = NULL -- '2016-01-01 00:00:00.000'
 ,@EndDate  DATETIME = NULL -- '2016-12-01 00:00:00.000'    
 ,@CompanyID  TINYINT = 0     
     
AS           
BEGIN              
 BEGIN TRY    
 SET NOCOUNT ON;     
     
 IF @FilterBy = 1  -----(1 = Not Hired)    
    BEGIN     
     SELECT     
     StatusText=1,    
     OAM.BillRateFromClient,    
     OAM.PayRateToCandidate,    
     HSM.HiringStatusText as 'HiringStatus',    
     OAM.CreatedDate OAMCDate,    
     OAM.ModifiedDate OAMMDate,    
     '' EMDate,    
     OAM.OfferAcceptedStartDate,    
     Ms.ActionTakenDate,    
     CM.ClientName,    
     RM.RequirementCode,    
     RM.RequirementOpenDate,    
     ClientHiringManagerName    
       = ( SELECT TOP 1 ClientHiringManagerName     
         FROM RequirementHiringManagerTxn RHMT WITH(NOLOCK)     
         LEFT OUTER JOIN ClientHiringManagerMaster CHMM WITH(NOLOCK)     
           ON RHMT.ClientHiringManagerID=CHMM.ClientHiringManagerID    
        Where RM.RequirementID=RHMT.RequirementID             
       ),    
     JTM.JobTitleText,    
     --RCname.DisplayUserName as RecruiterName,    
     RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)    
        INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID      
        WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3),    
     CC.FirstName,    
     CC.LastName,
	 CC.Email AS EmailTo,
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,    
     Birthdate = FORMAT(CC.Birthdate,'MM/dd'),     
     CC.CandidateID,    
     RM.RequirementID,    
     ACname.DisplayUserName as 'AccountManager',    
     CatM.CategoryName as RequirementCategory-- Added by Nehal for Export    
     ,gm.GenderText    
     ,hrm.HumanRaceText    
     ,e.EmploymentStartDate    
     ,enddate.EmploymentEndDate AS OfferAcceptedEndDate    
     ,OAM.Comment AS NotHiredComment     
     ,EPSD.ProjectStatusComment    
     ,EPSM.EmploymentProjectStatusText     
     ,EOATXN.EmploymentOATXNID    
     ,CTM.CityName AS CandidateCity    
     ,STM.StateName AS CandidateState    
     ,RCTM.CityName AS RequirementCity    
     ,RSTM.StateName AS RequirementState    
     ,Count(1)Over() as TotalCount    
     ,RM.JobTypeID as JobTypeID    
     from  OfferAcceptedMaster OAM WITH(NOLOCK)     
      inner join OfferAcceptedTXN OAT WITH(NOLOCK)  on OAM.OfferAcceptedID=OAT.OfferAcceptedID    
      inner join MultipleSelection MS WITH(NOLOCK)  on MS.MultipleSelectionID=OAT.MultipleSelectionID    
      inner join Selection S WITH(NOLOCK)     on S.SelectionID=MS.SelectionID    
      inner join RequirementMaster RM WITH(NOLOCK)  on RM.RequirementID=S.RequirementID    
      inner join JobTitleMaster JTM WITH(NOLOCK)   on JTM.JobTitleID=RM.JobTitleID    
      inner join ClientMaster CM WITH(NOLOCK)    on CM.ClientID=RM.ClientID    
      INNER JOIN CategoryMaster CatM WITH (NOLOCK)  on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export    
      inner join RequirementUserTxn RUT WITH(NOLOCK)  on RUT.RequirementID=RM.RequirementID    
      left outer join UserMaster RCName WITH(NOLOCK)  on RCName.UserID=RUT.ResourceCoordinator    
      left outer join UserMaster ACname WITH(NOLOCK)  on ACname.UserID=RUT.AccountManager    
      inner join CandidateMaster CC WITH(NOLOCK)   on CC.CandidateID=S.CandidateID    
      inner join SingleSelection SS WITH(NOLOCK)   on SS.SelectionID=S.SelectionID    
      inner join ActionMaster AM WITH(NOLOCK)    on AM.ActionID=SS.ActionID    
      inner join HiringStatusMaster HSM WITH(NOLOCK) on HSM.HiringStatusID=OAM.HiringStatusID    
      left JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
      LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID    
      LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
      LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID           
      LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID    
      LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID    
      Left OUTER JOIN CandidateContactTxn CTX WITH (NOLOCK) ON CTX.CandidateID = CC.CandidateID    
      Left OUTER JOIN AddressMaster AMM WITH (NOLOCK) ON AMM.AddressID = CTX.AddressID    
      Left OUTER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AMM.ZIPCodeID    
      Left OUTER JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID    
      Left OUTER JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID    
      Left Join RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID    
         Left OUTER JOIN AddressMaster RAM WITH (NOLOCK) ON RAM.AddressID = RL.AddressID    
         Left OUTER JOIN ZIPCodeMaster RZM WITH (NOLOCK) ON RZM.ZIPCodeID = RAM.ZIPCodeID    
         Left OUTER JOIN CityMaster RCTM WITH (NOLOCK) ON RCTM.CityID = RZM.CityID    
         Left OUTER JOIN StateMaster RSTM WITH (NOLOCK) ON RSTM.StateID = RCTM.StateID    
      LEFT OUTER JOIN (    
        SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,    
         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank    
         FROM EmploymentEnd)enddate     
        ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1    
          
      WHERE ( CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE)     
         BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)    
           AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)     
       AND OAM.HiringStatusID = 3)    
       AND SS.ActionID =  7             
       AND Ms.ActionTaken = 7 and cm.ClientID<>110    
       AND OAM.CompanyID = @CompanyID    
      ORDER BY OAM.ModifiedDate    
          
    END    
   ELSE IF @FilterBy = 2  -----(2 = Concluded)    
    BEGIN     
     SELECT      
     StatusText=2,    
     OAM.BillRateFromClient,    
     OAM.PayRateToCandidate,    
     ems.EmploymentProjectStatusText as 'HiringStatus' ,    
     OAM.CreatedDate OAMCDate,    
     OAM.ModifiedDate OAMMDate,    
     E.ModifiedDate EMDate,    
     OAM.OfferAcceptedStartDate,    
     Ms.ActionTakenDate,    
     CLI.ClientName,    
     RM.RequirementCode,    
     RM.RequirementOpenDate,    
     ClientHiringManagerName    
       = ( SELECT TOP 1 ClientHiringManagerName     
         FROM RequirementHiringManagerTxn RHMT WITH(NOLOCK)     
         LEFT OUTER JOIN ClientHiringManagerMaster CHMM WITH(NOLOCK)     
           ON RHMT.ClientHiringManagerID=CHMM.ClientHiringManagerID    
        Where RM.RequirementID=RHMT.RequirementID             
       ),    
     JTM.JobTitleText,    
     --RCname.DisplayUserName as RecruiterName,    
     RecruiterName = (SELECT TOP 1 um.DisplayUserName from MultipleSelection mss  WITH (NOLOCK)    
        INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID      
        WHERE Mss.SelectionID= SS.SelectionID and mss.ActionTaken = 3),    
     CM.FirstName,    
     CM.LastName,    
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,    
     Birthdate = FORMAT(CM.Birthdate,'MM/dd'),    
     CM.CandidateID,  
	 CM.Email AS EmailTo,
     RM.RequirementID,    
     AM.DisplayUserName as 'AccountManager',    
     CatM.CategoryName as RequirementCategory,-- Added by Nehal for Export    
    ExemptOT = (SELECT TOP 1 ExemptOverTimeRate     
        FROM EmploymentRate ER WITH (NOLOCK) WHERE ER.EmploymentOATXNID = eOTxn.EmploymentOATXNID) -- Added by Nehal for Exempt OT    
     ,gm.GenderText    
     ,hrm.HumanRaceText    
     ,e.EmploymentStartDate    
     ,enddate.EmploymentEndDate AS OfferAcceptedEndDate   
  ,OAM.Comment AS NotHiredComment  
     ,EPSD.ProjectStatusComment    
     ,EmS.EmploymentProjectStatusText    
     ,eOTxn.EmploymentOATXNID    
     ,CTM.CityName AS CandidateCity    
     ,STM.StateName AS CandidateState    
     ,RCTM.CityName AS RequirementCity    
     ,RSTM.StateName AS RequirementState    
     ,Count(1)Over() as TotalCount    
     ,RM.JobTypeID as JobTypeID    
    FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)    
       INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)    
        ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID    
       INNER JOIN MultipleSelection MS WITH(NOLOCK)     
        ON MS.MultipleSelectionID=oTxn.MultipleSelectionID    
         AND MS.ActionTaken=7    
       INNER JOIN Selection SS WITH(NOLOCK)    
        ON SS.SelectionID=MS.SelectionID    
       INNER JOIN SingleSelection SLS WITH(NOLOCK)     
        ON SLS.SelectionID=SS.SelectionID    
       INNER JOIN ActionMaster ATM WITH (NOLOCK) ON     
       SLS.ActionID = ATM.ActionID    
      INNER JOIN CandidateMaster CM WITH(NOLOCK)    
       ON CM.CandidateID=SS.CandidateID    
      INNER JOIN RequirementMaster RM WITH(NOLOCK)    
       ON RM.RequirementID=SS.RequirementID    
      INNER JOIN JobTitleMaster JTM WITH (NOLOCK)     
       ON JTM.JobTitleID=RM.JobTitleID    
      INNER JOIN CategoryMaster CatM WITH (NOLOCK) on CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export    
      INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)      
       on OAM.OfferAcceptedID = oTxn.OfferAcceptedID    
      INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)     
       on HSM.HiringStatusID=OAM.HiringStatusID    
    
      INNER JOIN ClientMaster CLI WITH(NOLOCK)    
       ON CLI.ClientID=RM.ClientID    
      LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)    
       ON RVM.RequirementID=RM.RequirementID    
      LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)    
       ON CCT.ClientContactTxnID=RVM.ClientContactTxnID    
      LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)    
       ON RUT.RequirementID=RM.RequirementID    
      LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)    
       ON AM.UserID=RUT.AccountManager    
      LEFT JOIN Employment E WITH (NOLOCK) on eOTxn.EmploymentOATXNID = E.EmploymentOATXNID    
      LEFT JOIN GenderMaster GM WITH (NOLOCK) ON GM.GenderID=E.GenderID    
      LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK) ON HRM.HumanRaceID=E.HumanRaceID    
      Left OUTER JOIN CandidateContactTxn CTX WITH (NOLOCK) ON CTX.CandidateID = CM.CandidateID    
      Left OUTER JOIN AddressMaster AMM WITH (NOLOCK) ON AMM.AddressID = CTX.AddressID    
      Left OUTER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AMM.ZIPCodeID    
      Left OUTER JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID    
      Left OUTER JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID    
      Left Join RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID    
         Left OUTER JOIN AddressMaster RAM WITH (NOLOCK) ON RAM.AddressID = RL.AddressID    
         Left OUTER JOIN ZIPCodeMaster RZM WITH (NOLOCK) ON RZM.ZIPCodeID = RAM.ZIPCodeID    
         Left OUTER JOIN CityMaster RCTM WITH (NOLOCK) ON RCTM.CityID = RZM.CityID    
         Left OUTER JOIN StateMaster RSTM WITH (NOLOCK) ON RSTM.StateID = RCTM.StateID    
      LEFT OUTER JOIN (    
        SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,    
         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank    
         FROM EmploymentEnd)enddate     
        ON enddate.EmploymentOATXNID = eOTxn.EmploymentOATXNID and enddate.destrank = 1    
    
      INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)    
       ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID    
      LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK)     
       ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID          
     WHERE EPSD.EmploymentProjectStatusMasterID not in (1,10,11)    
      AND CAST( ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) AS DATE)     
          BETWEEN  CAST(ISNULL(@StartDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)    
           AND CAST(ISNULL(@EndDate, ISNULL(enddate.EmploymentEndDate, E.ModifiedDate) ) AS DATE)       
      AND CLI.ClientID <> 110    
      AND OAM.CompanyID = @CompanyID    
     ORDER BY enddate.EmploymentEndDate     
          
    END    
    
 SET NOCOUNT OFF;    
 END TRY           
 BEGIN CATCH    
   EXEC uspErrorHandling     
 END CATCH;    
END

GO

