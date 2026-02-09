CREATE PROCEDURE [dbo].[Beta_Usp_PowerAuto_RequirementAssignToRecruiter] 
--=====================================================
--Author	    : sandip Patel
--Created ON	: 30 May 2025
--Description	: Get Detail of requirement assign
--Parameters	: EXEC [dbo].[Beta_Usp_PowerAuto_RequirementAssignToRecruiter] 129188
--======================================================   
@RequirementID INT  = 0 , @UserID INT  = 0 
AS
  	BEGIN TRY
  		BEGIN
  			SET NOCOUNT ON; 

				 
		SELECT DISTINCT AccountManager = UAM.DisplayUserName, SDM = USDM.DisplayUserName, 

		ClientName,   RM.RequirementCode,  RM.RequirementID, PositionsOpened,
		StatusName, ISNULL(RD.CreatedDate,RM.CreatedDate) as CreatedDate, CAT.CategoryName as Category ,msp.MSPName as MSP, 
		Club.Clubname as Club, cnt.CountryName, [Priority] = ISNULL((Select Top 1 PRi.PriorityText FROM Selection S WITH (NOLOCK)
					LEFT OUTER JOIN PriorityMaster PRi WITH(NOLOCK) ON PRI.PriorityID = S.PriorityID
					Where S.RequirementID = RM.RequirementID),'Not Set'),
		RecruitingManager = URM.DisplayUserName, RecruitingLead = URL1.DisplayUserName, DirectorFulfillment = DFFill.DisplayUserName,
		JT.JobTitleText as JobTitle,
		RC.DisplayUserName as RecruiterName, RC.UserEmail as RecruiterEmail
        FROM  DBO.RequirementMaster RM WITH (NOLOCK)  
                INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                INNER JOIN JobtitleMaster JT WITH (NOLOCK) ON JT.JobTitleID = RM.JobTitleID
                LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
                INNER JOIN RequirementAssignTxn ASTxn WITH (NOLOCK) ON ASTxn.RequirementID = RM.RequirementID
                LEFT JOIN UserMaster RC WITH (NOLOCK) ON RC.UserID = ASTxn.UserID 
                LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
                LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
                LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID
                LEFT OUTER JOIN UserMaster DFFill WITH (NOLOCK) ON DFFill.UserID = rmTxn.DirectorFulfillmentID
                LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
				LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
                LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                LEFT OUTER JOIN MSPMaster msp With(NOLOCK) on msp.MSPMasterid = cm.MSPMasterid 
				LEFT OUTER JOIN CategoryMaster CAT With(NOLOCK) on CAT.CategoryId = RM.CategoryId
				LEFT OUTER JOIN ClubMaster Club With(NOLOCK) on CAT.Clubid = Club.Clubid
				LEFT OUTER JOIN CountryMaster cnt With(NOLOCK) on cnt.Countryid = rm.Countryid
				LEFT OUTER JOIN UserMaster URM WITH (NOLOCK) ON URM.UserID = rmTxn.RecruitingManager
				LEFT OUTER JOIN UserMaster URL1 WITH (NOLOCK) ON URL1.UserID = rmTxn.RecruitingLead
				WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as date)  >= cast('2018-01-01' as date) 
				 	 AND RM.ClientID <> 110  
					 AND rm.RequirementID = @RequirementID
					 AND ASTxn.IsRequirementAssignedActive = 1
					 AND ASTxn.UserID = @UserID
					-- AND ASTxn.IsPrimary = 1 

  			SET NOCOUNT OFF;
  
  		END
  	END TRY
  
  	BEGIN CATCH
  		EXEC uspErrorHandling
     END CATCH;

GO

