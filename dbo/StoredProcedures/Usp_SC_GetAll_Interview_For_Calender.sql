CREATE PROCEDURE [Usp_SC_GetAll_Interview_For_Calender]      
-- =============================================      
-- Author  : Haresh Kyada      
-- Create Date : 27 May 2022      
-- Description : Get all interview for render into calender based on client and date range      
-- EXEC Usp_SC_GetAll_Interview_For_Calender 0,'06/01/2022','06/30/2022', 110,6,1,100,'InterviewID','DESC','','',''      
-- =============================================      
@View INT = 0      
,@StartDate DATETIME=NULL      
,@EndDate DATETIME=NULL      
,@ClientID INT = 0      
,@UserID INT = 0      
,@PageNo INT = 1      
,@PageSize INT = 10      
,@OrderBy VARCHAR(50)='InterviewID'      
,@SortBy VARCHAR(5)='DESC'      
,@CityNames AS VARCHAR(2000) = NULL      
,@StateNames AS VARCHAR(2000) = NULL      
,@ZipcodeNames AS VARCHAR(2000) = NULL      
,@SearchText AS VARCHAR(2000) = NULL
,@CompanyID INT=0
AS      
     BEGIN      
         SET NOCOUNT ON;      
            BEGIN TRY       
   DECLARE @SPClientID INT=0      
   SELECT @SPClientID=@ClientID--ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID      
      
   SET @EndDate = DATEADD(ms, 86399997, @EndDate);      
      
   --IF NOT EXISTS (SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE UserEmail = (SELECT TOP 1 UserEmail from TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserId=@UserID))      
   -- BEGIN      
   --  DECLARE @UserRoleID INT=40 --Employer --check based on production if       
   --  INSERT INTO UserMaster(UserEmail,Password,RoleID,DisplayuserName,IsActive,IsRemote,IsCallScriptEnabled,LocationID,CompanyID)      
   --  SELECT UserEmail,Password,@UserRoleID,DisplayuserName,IsActive,IsRemote,IsCallScriptEnabled,LocationID,CompanyID      
   --  FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) where UserId=@UserID      
   --  SET @UserID = IDENT_CURRENT('UserMaster');       
   -- END      
   --ELSE      
   -- BEGIN      
   --  SET @UserID = (SELECT TOP 1 um.UserId FROM UserMaster um WITH(NOLOCK)      
   --  INNER JOIN  ClientUserTxn CT WITH(NOLOCK)       
   --   ON CT.UserID=Um.UserID      
   --  WHERE UserEmail = (SELECT TOP 1 UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK)  WHERE UserId=@UserID)      
   --  AND um.RoleID=40)      
   -- END       
      
      
      
   DECLARE @Cnt INT=1      
   DECLARE @RequirementSearch TABLE (ID int , RequirementID INT)       
   DECLARE @FinalRequirementSearch TABLE (RequirementID INT, CNT INT)      
      
   INSERT INTO @RequirementSearch (ID, RequirementID)      
   SELECT DISTINCT @Cnt, RM.RequirementID      
   FROM RequirementMaster RM WITH (NOLOCK)      
   INNER JOIN ClientMaster CM WITH (NOLOCK)       
    ON CM.ClientID = RM.ClientID      
   INNER JOIN Selection S WITH(NOLOCK)      
    ON S.RequirementID=RM.RequirementID      
   INNER JOIN MultipleSelection MS WITH(NOLOCK)      
    ON MS.SelectionID=S.SelectionID      
   INNER JOIN InterviewTxn iTxn WITH(NOLOCK)      
    ON iTxn.MultipleSelectionID=Ms.MultipleSelectionID      
   WHERE RM.ClientID = @SPClientID  AND RM.CompanyID=@CompanyID     
         
   if(@SearchText IS NOT NULL AND @SearchText <>'')      
    BEGIN      
     SET @Cnt = @Cnt + 1      
     INSERT INTO @RequirementSearch (ID, RequirementID)      
      SELECT @Cnt, RM.RequirementID       
      FROM RequirementMaster RM WITH (NOLOCK)      
       INNER JOIN Selection S WITH(NOLOCK)      
        ON S.RequirementID=RM.RequirementID      
       INNER JOIN MultipleSelection MS WITH(NOLOCK)      
        ON MS.SelectionID=S.SelectionID      
       INNER JOIN InterviewTxn iTxn WITH(NOLOCK)      
        ON iTxn.MultipleSelectionID=Ms.MultipleSelectionID      
       INNER JOIN JobTitleMaster JM WITH (NOLOCK)      
        ON JM.JobTitleID= RM.JobTitleID      
       WHERE JM.JobTitleText IN (SELECT Data FROM dbo.Udf_SC_Split(@SearchText,','))      
       AND EXISTS      
        (      
          SELECT 1      
          FROM @RequirementSearch t1      
          WHERE t1.RequirementID = rm.RequirementID      
        )        
    END      
---------------------- City Wise Search --------------      
   IF @CityNames IS NOT NULL AND @CityNames <> ''      
    BEGIN      
     SET @Cnt = @Cnt + 1      
     INSERT INTO @RequirementSearch (ID, RequirementID)      
      SELECT @Cnt, RM.RequirementID       
      FROM RequirementMaster RM WITH (NOLOCK)      
       INNER JOIN Selection S WITH(NOLOCK)      
        ON S.RequirementID=RM.RequirementID      
       INNER JOIN MultipleSelection MS WITH(NOLOCK)      
        ON MS.SelectionID=S.SelectionID      
       INNER JOIN InterviewTxn iTxn WITH(NOLOCK)      
        ON iTxn.MultipleSelectionID=Ms.MultipleSelectionID      
       INNER JOIN RequirementLocation RL WITH (NOLOCK)      
        ON RM.RequirementID = RL.RequirementID      
       INNER JOIN AddressMASter AM WITH (NOLOCK)      
        ON RL.AddressID = AM.AddressID      
       INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)      
        ON AM.ZIPCodeID = ZCM.ZIPCodeID      
       INNER JOIN CityMaster CM WITH (NOLOCK)      
        ON CM.CityID = ZCM.CityID       
       INNER JOIN StateMaster SM WITH (NOLOCK)      
        ON SM.StateID = CM.StateID      
       WHERE CM.CityName IN (SELECT Data FROM dbo.Udf_SC_Split(@CityNames,','))      
       AND EXISTS      
        (      
          SELECT 1      
          FROM @RequirementSearch t1      
          WHERE t1.RequirementID = rm.RequirementID      
        )           
             
    END;        
--------------------------- END ----------------------      
      
---------------------- State Wise Search --------------      
   IF @StateNames IS NOT NULL AND @StateNames <> ''      
    BEGIN      
     SET @Cnt = @Cnt + 1      
     INSERT INTO @RequirementSearch (ID, RequirementID)      
      SELECT @Cnt, RM.RequirementID       
      FROM RequirementMaster RM WITH (NOLOCK)      
       INNER JOIN Selection S WITH(NOLOCK)      
        ON S.RequirementID=RM.RequirementID      
       INNER JOIN MultipleSelection MS WITH(NOLOCK)      
        ON MS.SelectionID=S.SelectionID      
       INNER JOIN InterviewTxn iTxn WITH(NOLOCK)      
        ON iTxn.MultipleSelectionID=Ms.MultipleSelectionID      
       INNER JOIN RequirementLocation RL WITH (NOLOCK)      
        ON RM.RequirementID = RL.RequirementID      
       INNER JOIN AddressMASter AM WITH (NOLOCK)      
        ON RL.AddressID = AM.AddressID      
       INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK)      
        ON AM.ZIPCodeID = ZCM.ZIPCodeID      
       INNER JOIN CityMaster CM WITH (NOLOCK)      
        ON CM.CityID = ZCM.CityID       
       INNER JOIN StateMaster SM WITH (NOLOCK)      
        ON SM.StateID = CM.StateID      
       WHERE SM.StateName IN (SELECT Data FROM dbo.Udf_SC_Split(@StateNames,','))      
       AND EXISTS      
        (      
          SELECT 1      
          FROM @RequirementSearch t1      
          WHERE t1.RequirementID = rm.RequirementID      
        )                 
    END;        
--------------------------- END ----------------------      
      
---------------------- Zipcode Wise Search -----------      
   IF @ZipcodeNames IS NOT NULL AND @ZipcodeNames <> ''      
    BEGIN      
     SET @Cnt = @Cnt + 1      
     INSERT INTO @RequirementSearch (ID, RequirementID)      
      SELECT @Cnt, RM.RequirementID       
      FROM RequirementMaster RM WITH (NOLOCK)      
       INNER JOIN Selection S WITH(NOLOCK)      
        ON S.RequirementID=RM.RequirementID      
       INNER JOIN MultipleSelection MS WITH(NOLOCK)      
        ON MS.SelectionID=S.SelectionID      
       INNER JOIN InterviewTxn iTxn WITH(NOLOCK)      
        ON iTxn.MultipleSelectionID=Ms.MultipleSelectionID      
       INNER JOIN   RequirementLocation RL WITH (NOLOCK)      
        ON RM.RequirementID = RL.RequirementID      
       INNER  JOIN AddressMASter AM WITH (NOLOCK)      
        ON RL.AddressID = AM.AddressID      
       INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK)      
        ON AM.ZIPCodeID = ZCM.ZIPCodeID      
       INNER JOIN CityMaster CM WITH (NOLOCK)      
        ON CM.CityID = ZCM.CityID       
       INNER JOIN StateMaster SM WITH (NOLOCK)      
        ON SM.StateID = CM.StateID      
       WHERE ZCM.ZIPCode IN (SELECT Data FROM dbo.Udf_SC_Split(@ZipcodeNames,','))      
       AND EXISTS      
        (      
          SELECT 1      
          FROM @RequirementSearch t1      
          WHERE t1.RequirementID = rm.RequirementID      
        )                 
    END;      
         
         
   ;WITH ReqIDs  AS       
     (      
      SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID) RN,       
      tt.RequirementID       
      FROM @RequirementSearch tt      
     )       
     INSERT INTO @FinalRequirementSearch(RequirementID, CNT)      
     SELECT ttt.RequirementID,rn      
     FROM ReqIDs  ttt       
   WHERE rn = @cnt       
      
         
         
            IF(@View=0)      
    BEGIN      
     SELECT       
      IM.InterviewID,      
       CM.CandidateID      
      ,isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') CandidateName       
      ,RM.RequirementCode                
      ,IM.Duration      
      ,JM.JobTitleText       
      ,CM.Email      
      ,ID.VideoUrl      
      ,UM.UserEmail as AdminEmail      
      ,HM.Email as HiringManagerEmail      
      ,Tz.Identifier as  UserTimezone       
      ,ID.InterviewAppeal      
      ,ID.InterviewType          
      ,ISNULL(islot.InterviewDateTime,ID.InterviewDateTime) as StartDate      
      ,StartTimeDate=CAST(CONVERT(Varchar(10), ISNULL(islot.InterviewDateTime,ID.InterviewDateTime) , 112) + ' ' + CONVERT(Varchar(8), isnull(ID.InterviewStartTime,islot.InterviewStartTime)) AS DateTime)             
      ,EndTimeDate=CAST(CONVERT(Varchar(10), ISNULL(islot.InterviewDateTime,ID.InterviewDateTime) , 112) + ' ' + CONVERT(Varchar(8),isnull(ID.InterviewEndTime,islot.InterviewEndTime)) AS DateTime)             
            
      ,3 as TalentChannelID      
      ,iResult.InterviewResultText      
      ,iResult.InterviewResultID      
      ,UserTypeID=ISNULL(UserTypeID,4)      
      ,ID.InterviewDetailID      
      ,RM.RequirementID      
     FROM InterviewMaster IM WITH(NOLOCK)      
      INNER JOIN InterviewTxn iTxn WITH(NOLOCK)      
       ON iTxn.InterviewID=IM.InterviewID      
            
      INNER JOIN MultipleSelection MS with (NoLock)       
       ON MS.MultipleSelectionID = iTxn.MultipleSelectionID      
      INNER JOIN Selection S WITH (NOLOCK)       
       ON S.SelectionID=MS.SelectionID         
      INNER JOIN InterviewDetail ID WITH(NOLOCK)      
        ON ID.InterviewID=IM.InterviewID      
      INNER JOIN InterviewResultMaster iResult WITH(NOLOCK)      
       ON iResult.InterviewResultID=ID.InterviewResultID      
      LEFT JOIN (SELECT       
        InterviewTimeSlotTxnID      
        ,InterviewID      
        ,InterviewDetailID      
        ,Row_Number()Over(Partition By InterviewID Order by InterviewTimeSlotTxnID ASC)SeqNum      
       FROM InterviewTimeSlotTxn with (noLock)       
       WHERE IsActive=1 Group BY InterviewTimeSlotTxnID,InterviewID,InterviewDetailID      
      )SlotBy ON SlotBy.InterviewID=IM.InterviewID AND SlotBy.InterviewDetailID=ID.InterviewDetailID AND SeqNum=1       
             
      LEFT JOIN InterviewTimeSlotTxn islot WITH (NOLOCK)        
       ON islot.InterviewTimeSlotTxnID=SlotBy.InterviewTimeSlotTxnID and islot.InterviewID=IM.InterviewID       
             
      INNER JOIN CandidateMaster CM WITH (NOLOCK)       
       ON CM.CandidateID=S.CandidateID      
      INNER JOIN RequirementMaster RM WITH (NOLOCK)       
       ON RM.RequirementID = S.RequirementID      
      INNER JOIN @FinalRequirementSearch filter      
       ON filter.RequirementID=RM.RequirementID            
      INNER JOIN ClientMaster CC WITH (NOLOCK)       
       ON  CC.ClientID = RM.ClientID      
      INNER JOIN  JobTitleMaster JM WITH (NOLOCK)       
       ON  JM.JobTitleID = RM.JobTitleID       
      INNER JOIN  RequirementUserTxn RU WITH (NOLOCK)        
       ON Ru.RequirementID = RM.RequirementID       
      INNER JOIN UserMaster UM WITH (NOLOCK)       
       ON UM.UserID= RU.AccountManager      
      LEFT JOIN ClientHiringManagerMaster HM WITH (NOLOCK)       
       ON HM.ClientHiringManagerID= IM.ClientHiringManagerID      
      LEFT JOIN ClientUserTxn CUT  WITH (NOLOCK)       
       ON HM.ClientHiringManagerID= CUT.ClientHiringManagerID      
      LEFT JOIN UserMaster U WITH (NOLOCK)       
       ON U.UserID= CUT.UserID      
      LEFT JOIN Timezone TZ WITH (NOLOCK)       
       ON ID.TimeZoneID =TZ.Id        
            WHERE IM.InterviewDateTime BETWEEN @StartDate AND @EndDate      
       AND( CUT.UserID=@UserID       
       OR  IM.InterviewID IN(SELECT InterviewID FROM interviewAttendeesTxn iTxn WITH(NOLOCK)       
        INNER JOIN ClientUserTxn cTxn WITH(NOLOCK)       
         ON iTxn.ClientHiringManagerID=cTxn.ClientHiringManagerID      
        WHERE IsConfirm=1 And cTxn.UserID=@UserID)      
        )                                 
    END      
   ELSE      
    BEGIN      
     DECLARE @firstRecord INT;      
           
     SET @firstRecord = (@pageNo - 1) * @pageSize;      
     SELECT       
      IM.InterviewID,      
       CM.CandidateID      
      ,isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') CandidateName       
      ,RM.RequirementCode                
      ,IM.Duration      
      ,JM.JobTitleText       
      ,CM.Email      
      ,ID.VideoUrl      
      ,UM.UserEmail as AdminEmail      
      ,HM.Email as HiringManagerEmail      
      ,Tz.Identifier as  UserTimezone       
      ,ID.InterviewAppeal      
      ,ID.InterviewType          
      ,ISNULL(islot.InterviewDateTime,ID.InterviewDateTime) as StartDate      
      ,StartTimeDate=CAST(CONVERT(Varchar(10), ISNULL(islot.InterviewDateTime,ID.InterviewDateTime) , 112) + ' ' + CONVERT(Varchar(8), isnull(ID.InterviewStartTime,islot.InterviewStartTime)) AS DateTime)             
      ,EndTimeDate=CAST(CONVERT(Varchar(10), ISNULL(islot.InterviewDateTime,ID.InterviewDateTime) , 112) + ' ' + CONVERT(Varchar(8),isnull(ID.InterviewEndTime,islot.InterviewEndTime)) AS DateTime)             
      ,3 as TalentChannelID      
      ,iResult.InterviewResultText      
      ,iResult.InterviewResultID      
      ,UserTypeID=ISNULL(UserTypeID,4)      
      ,ID.InterviewDetailID      
      ,RM.RequirementID      
     FROM InterviewMaster IM WITH(NOLOCK)      
      INNER JOIN InterviewTxn iTxn WITH(NOLOCK)      
       ON iTxn.InterviewID=IM.InterviewID      
            
      INNER JOIN MultipleSelection MS with (NoLock)       
       ON MS.MultipleSelectionID = iTxn.MultipleSelectionID      
      INNER JOIN Selection S WITH (NOLOCK)       
       ON S.SelectionID=MS.SelectionID          
      INNER JOIN InterviewDetail ID WITH(NOLOCK)      
        ON ID.InterviewID=IM.InterviewID      
      INNER JOIN InterviewResultMaster iResult WITH(NOLOCK)      
       ON iResult.InterviewResultID=ID.InterviewResultID      
      LEFT JOIN (SELECT       
        InterviewTimeSlotTxnID      
        ,InterviewID      
        ,InterviewDetailID      
        ,Row_Number()Over(Partition By InterviewID Order by InterviewTimeSlotTxnID ASC)SeqNum      
       FROM InterviewTimeSlotTxn with (noLock)       
       WHERE IsActive=1 Group BY InterviewTimeSlotTxnID,InterviewID,InterviewDetailID      
      )SlotBy ON SlotBy.InterviewID=IM.InterviewID AND SlotBy.InterviewDetailID=ID.InterviewDetailID AND SeqNum=1       
             
      LEFT JOIN InterviewTimeSlotTxn islot WITH (NOLOCK)        
       ON islot.InterviewTimeSlotTxnID=SlotBy.InterviewTimeSlotTxnID and islot.InterviewID=IM.InterviewID       
      INNER JOIN CandidateMaster CM WITH (NOLOCK)       
       ON CM.CandidateID=S.CandidateID      
      INNER JOIN RequirementMaster RM WITH (NOLOCK)       
       ON RM.RequirementID = S.RequirementID      
      INNER JOIN @FinalRequirementSearch filter      
       ON filter.RequirementID=RM.RequirementID            
      INNER JOIN ClientMaster CC WITH (NOLOCK)       
       ON  CC.ClientID = RM.ClientID      
      INNER JOIN  JobTitleMaster JM WITH (NOLOCK)       
   ON  JM.JobTitleID = RM.JobTitleID       
      INNER JOIN  RequirementUserTxn RU WITH (NOLOCK)        
       ON Ru.RequirementID = RM.RequirementID       
      INNER JOIN UserMaster UM WITH (NOLOCK)       
       ON UM.UserID= RU.AccountManager      
      LEFT JOIN ClientHiringManagerMaster HM WITH (NOLOCK)       
       ON HM.ClientHiringManagerID= IM.ClientHiringManagerID      
      LEFT JOIN ClientUserTxn CUT  WITH (NOLOCK)       
       ON HM.ClientHiringManagerID= CUT.ClientHiringManagerID      
      LEFT JOIN UserMaster U WITH (NOLOCK)       
       ON U.UserID= CUT.UserID      
      LEFT JOIN Timezone TZ WITH (NOLOCK)       
       ON ID.TimeZoneID =TZ.Id         
      WHERE( CUT.UserID=@UserID       
       OR  IM.InterviewID IN(SELECT InterviewID FROM interviewAttendeesTxn iTxn WITH(NOLOCK)       
        INNER JOIN ClientUserTxn cTxn WITH(NOLOCK)       
         ON iTxn.ClientHiringManagerID=cTxn.ClientHiringManagerID      
        WHERE IsConfirm=1 And cTxn.UserID=@UserID)      
        )      
            ORDER BY CASE      
                              WHEN @OrderBy = 'JobTitleText'      
                                   AND @SortBy = 'ASC'      
                              THEN JobTitleText      
                          END ASC,      
                          CASE      
                              WHEN @OrderBy = 'JobTitleText'      
                                   AND @SortBy = 'DESC'      
                              THEN JobTitleText      
END DESC,      
                          CASE      
                              WHEN @OrderBy = 'CandidateName'      
                                    AND @SortBy = 'ASC'      
                              THEN CM.FirstName      
                          END ASC,      
                          CASE      
                              WHEN @OrderBy = 'CandidateName'      
                                     AND @SortBy = 'DESC'      
                              THEN CM.FirstName      
                          END DESC,      
                          CASE      
                              WHEN @OrderBy = 'StartDate'      
                                  AND @SortBy = 'ASC'      
                              THEN IM.InterviewDateTime      
                          END ASC,      
                          CASE      
                              WHEN @OrderBy = 'StartDate'      
                                   AND @SortBy = 'DESC'      
                              THEN IM.InterviewDateTime      
                          END DESC      
      OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY      
                         OPTION(RECOMPILE);        
    END      
   END TRY      
         BEGIN CATCH      
             EXEC dbo.Usperrorhandling;      
         END CATCH;      
         SET NOCOUNT OFF;      
     END

GO

