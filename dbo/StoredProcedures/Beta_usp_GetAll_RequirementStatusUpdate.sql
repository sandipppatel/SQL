CREATE PROCEDURE [Beta_usp_GetAll_RequirementStatusUpdate]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 27-10-2017  
-- Description : Get Selected RequirementStatusUpdate for individual   
-- exec Beta_usp_GetAll_RequirementStatusUpdate '45897,45898',1341  

--update History
--Name			Date			Desc
--Haresh Kyada	10 Nov 2024		remove is not required if any default email want to send email then user must type in emailto textbox
-- =============================================  
 @RequirementIDs varchar(max)=null,  
 @UserID int  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  Declare @EmailTo  varchar(max),@EmailCc varchar(max)  
  
  DECLARE @tblType TABLE  
        (  
          rowId INT,  
          RequirementID INT  
        )  
  
  INSERT INTO @tblType  
  SELECT *  
  FROM DelimitedSplit8K(@RequirementIDs, ',')  
  
  
    
  
  select @EmailTo=STUFF((SELECT ';'+ UM.UserEmail FROM UserMaster UM WITH (NOLOCK)   
   WHERE Um.UserID in (SELECT RUT.AccountManager FROM  RequirementUserTxn RUT WITH (NOLOCK)   
    INNER JOIN @tblType tb ON   
     tb.RequirementID=RUT.RequirementID)  
    FOR XML PATH('')),1,1,'')  
  
  select @EmailCc=STUFF((select ';'+ UserEmail from  
  (SELECT DISTINCT UM.UserEmail FROM UserMaster UM WITH (NOLOCK)   
   INNER JOIN  RequirementAssignTxn RUT WITH (NOLOCK) ON  
     um.UserID=RUT.UserID AND RUT.IsRequirementAssignedActive = 1 AND UM.IsActive = 1  
   INNER JOIN @tblType tb ON   
     tb.RequirementID=RUT.RequirementID  
  UNION  
  SELECT DISTINCT UM.UserEmail FROM UserMaster UM WITH (NOLOCK)   
   INNER JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  
     um.UserID=RUT.TeamLead   
   INNER JOIN @tblType tb ON   
     tb.RequirementID=RUT.RequirementID)a  
    FOR XML PATH('')),1,1,'')  
  
     --remove is not required if any default email want to send email then user must type in emailto textbox
	 --Haresh Kyada 11/10/2024
   --IF @EmailTo is null  
   -- BEGIN  
   --  SET @EmailTo='dharac@rangam.com'  
   -- END  
   --ELSE  
   -- BEGIN  
   --  SET @EmailTo=@EmailTo  
   -- END   
  Select TeamLead=UM.DisplayUserName,AccountManager=AMUser.DisplayUserName  
   ,EmailTo=@EmailTo  
   ,EmailCC=@EmailCc
    FROM requirementusertxn RUT WITH(NOLOCK)
  INNER JOIN @tblType tt
		ON tt.RequirementID=RUT.RequirementID
   LEFT JOIN UserMaster UM WITH (NOLOCK)   
		ON RUT.TeamLead=UM.UserID  
   LEft JOIN UserMaster AMUser WITH (NOLOCK) ON  
     AMUser.UserID=RUT.AccountManager  

	--reporting person name display wrong account manager actual need to display requirment AM and TL name
  --Select TeamLead=UM.DisplayUserName,AccountManager=AMUser.DisplayUserName  
  -- ,EmailTo=@EmailTo  
  -- ,EmailCC=@EmailCc  
  -- FROM UserMaster UM WITH (NOLOCK)   
  -- LEFT JOIN UserReportAuthority UAR WITH (NOLOCK) ON  
  --   UAR.UserID=UM.UserID  
  -- LEft JOIN UserMaster AMUser WITH (NOLOCK) ON  
  --   AMUser.UserID=UAR.ParentUserID  
  --WHERE um.UserID=@UserID    
  
  
  
  SELECT DISTINCT RM.RequirementID  
   ,RequirementOpenDate=isnull(rm.ModifiedDate,rm.CreatedDate)  
   ,RequirementCode=RM.RequirementCode +', '+isnull(JTM.JobTitleText,'')  
    +', '+isnull(city.CityName,'')  
    +', '+isnull(sm.StateShortName,'')  
    --+' '+isnull(zm.ZIPCode,'')   
   ,CM.ClientName   
   ,isnull(CASE WHEN PositionsOpened = 0 OR PositionsOpened IS NULL  
      THEN Slots-isnull(ts.TotalSubmission,0)  
     ELSE  
      CASE WHEN Slots = 0 OR Slots IS NULL  
       THEN PositionsOpened - isnull(ts.TotalSubmission,0)  
      ELSE   
       (PositionsOpened * Slots) - isnull(ts.TotalSubmission,0)  
      END  
  
    END,0) AS OpenSlots,  
   TotalSubmission=isnull(Ts.TotalSubmission,0),  
   isnull(CASE WHEN PositionsOpened = 0 OR PositionsOpened IS NULL THEN   
      Slots  
     ELSE  
      CASE WHEN Slots = 0 OR Slots IS NULL  
       THEN PositionsOpened   
      ELSE   
       (PositionsOpened * Slots)  
      END  
  
    END,0)as TotalSlots  
      
   ,Owners= STUFF((SELECT CASE WHEN IsPrimary = 1 THEN ' Primary ' ELSE ' Secondary ' END + ' / '+  UM.DisplayUserName FROM RequirementAssignTxn RAS WITH (NOLOCK)   
   INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=RAS.USERID WHERE ras.IsRequirementAssignedActive=1 AND  RAS.RequirementID = RM.RequirementID ORDER BY   IsPrimary DESC FOR XML PATH('')),1,1,'')  
   ,SDMUser.DisplayUserName as SDM  
   ,TLRemarks = ''  
   , RPT.Points  
  from RequirementMaster RM with(nolock)  
   inner join JobTitleMaster JTM with(nolock)  
    on jtm.jobtitleId=RM.jobtitleID  
   inner join ClientMaster CM with(nolock)  
    on CM.ClientID=RM.ClientID  
   LEFT JOIN RequirementLocation RL with(nolock)  
    on RL.RequirementID=RM.RequirementID  
   LEFT JOIN RequirementAssignTxn RAT with(nolock)  
    on RAT.RequirementID=RM.RequirementID  
   LEFT JOIN AddressMaster AM with(nolock)  
    on AM.AddressID=RL.AddressID  
   LEFT JOIN ZIPCodeMaster ZM with(nolock)  
    on ZM.ZIPCodeID=AM.ZIPCodeID  
   LEFT JOIN CityMaster City  with(nolock)  
    on City.CityID=zm.CityID  
   LEFT JOIN StateMaster SM with(nolock)  
    on SM.StateID=City.StateID  
   LEFT  JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = RM.RequirementID  
   LEFT JOIN UserMaster SDMUser WITH(NOLOCK) ON rutxn.SDMID=SDMUser.UserID  
   LEFT OUTER JOIN   
   (  
    SELECT isnull(Count(0),0) TotalSubmission , s.RequirementID  
    FROM dbo.Selection S WITH (NOLOCK)  
    INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
    INNER JOIN dbo.MultipleSelection  MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
    INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
    INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID  
      
    WHERE ss.ActionID >= 3 AND SM.SubmissionStatus = 2  
     AND SS.ActionID NOT IN (  
      8  
      ,9  
      )   
      group by s.RequirementID  
     
   ) AS TS on  TS.RequirementID = RM.RequirementID  
   INNER JOIN @tblType tb on tb.RequirementID=RM.RequirementID  
   LEFT JOIN   
        (  
          SELECT  RequirementID, MAX(PriorityDateFrom)AS PriorityDateFrom,IsPriority FROM RequirementPriorityStartDate WITH (NOLOCK) WHERE IsPriority=1   
          GROUP BY RequirementID,IsPriority    
        )ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID  
        LEFT JOIN RequirementPointsTxn RPT WITH(NOLOCK) ON RPT.RequirementID = RM.RequirementID  
     
   --WHERE RAT.IsPrimary = 1  
  
  -- UNION ALL  
  
  -- SELECT RM.RequirementID  
  -- ,RequirementOpenDate=isnull(rm.ModifiedDate,rm.CreatedDate)  
  -- ,RequirementCode=RM.RequirementCode +', '+isnull(JTM.JobTitleText,'')  
  --  +', '+isnull(city.CityName,'')  
  --  +', '+isnull(sm.StateShortName,'')  
  --  --+' '+isnull(zm.ZIPCode,'')   
  -- ,CM.ClientName   
  -- ,isnull(CASE WHEN PositionsOpened = 0 OR PositionsOpened IS NULL  
  --    THEN Slots-isnull(ts.TotalSubmission,0)  
  --   ELSE  
  --    CASE WHEN Slots = 0 OR Slots IS NULL  
  --     THEN PositionsOpened - isnull(ts.TotalSubmission,0)  
  --    ELSE   
  --     (PositionsOpened * Slots) - isnull(ts.TotalSubmission,0)  
  --    END  
  
  --  END,0) AS OpenSlots,  
  -- TotalSubmission=isnull(Ts.TotalSubmission,0),  
  -- isnull(CASE WHEN PositionsOpened = 0 OR PositionsOpened IS NULL THEN   
  --    Slots  
  --   ELSE  
  --    CASE WHEN Slots = 0 OR Slots IS NULL  
  --     THEN PositionsOpened   
  --    ELSE   
  --     (PositionsOpened * Slots)  
  --    END  
  
  --  END,0)as TotalSlots  
  -- ,Owners=STUFF((SELECT ' / '+  UM.DisplayUserName FROM RequirementAssignTxn RAS WITH (NOLOCK)   
  -- INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=RAS.USERID WHERE ras.IsRequirementAssignedActive=1 AND  RAS.RequirementID = RM.RequirementID AND IsPrimary = 0 FOR XML PATH('')),1,1,'')  
  -- ,TLRemarks = '1. What was your strategy for recruiting?              2. What were the challenges you faced?                  3. How did you resolved that?'   
  --from RequirementMaster RM with(nolock)  
  -- inner join JobTitleMaster JTM with(nolock)  
  --  on jtm.jobtitleId=RM.jobtitleID  
  -- inner join ClientMaster CM with(nolock)  
  --  on CM.ClientID=RM.ClientID  
  -- LEFT JOIN RequirementLocation RL with(nolock)  
  --  on RL.RequirementID=RM.RequirementID  
  -- LEFT JOIN AddressMaster AM with(nolock)  
  --  on AM.AddressID=RL.AddressID  
  -- LEFT JOIN ZIPCodeMaster ZM with(nolock)  
  --  on ZM.ZIPCodeID=AM.ZIPCodeID  
  -- LEFT JOIN CityMaster City  with(nolock)  
  --  on City.CityID=zm.CityID  
  -- LEFT JOIN StateMaster SM with(nolock)  
  --  on SM.StateID=City.StateID  
  -- LEFT OUTER JOIN   
  -- (  
  --  SELECT isnull(Count(0),0) TotalSubmission , s.RequirementID  
  --  FROM dbo.Selection S WITH (NOLOCK)  
  --  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
  --  INNER JOIN dbo.MultipleSelection  MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
  --  INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
  --  INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID  
  --  WHERE ss.ActionID >= 3 AND SM.SubmissionStatus = 2  
  --   AND SS.ActionID NOT IN (  
  --    8  
  --    ,9  
  --    )   
  --    group by s.RequirementID  
     
  -- ) AS TS on  TS.RequirementID = RM.RequirementID  
  -- INNER JOIN @tblType tb on tb.RequirementID=RM.RequirementID  
    
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

