CREATE PROCEDURE [usp_GetAll_RequirementStatusUpdate]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 27-10-2016
-- Description	: Get Selected RequirementStatusUpdate for individual 
-- exec usp_GetAll_RequirementStatusUpdate '32177, 32176, 32171, 32170, 32167, 32140, 32127, 32125, 32110, 32104, 32090, 32078, 32066, 32034, 32032, 32011, 31995, 31989, 31984',209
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

			 
			IF @EmailTo is null
				BEGIN
					SET @EmailTo='dharac@rangam.com'
				END
			ELSE
				BEGIN
					SET @EmailTo=@EmailTo +';dharac@rangam.com'
				END	

		
		Select TeamLead=UM.DisplayUserName,AccountManager=AMUser.DisplayUserName
			,EmailTo=@EmailTo
			,EmailCC=@EmailCc
		 FROM UserMaster UM WITH (NOLOCK) 
			LEFT JOIN UserReportAuthority UAR WITH (NOLOCK) ON
				 UAR.UserID=UM.UserID
			LEft JOIN UserMaster AMUser WITH (NOLOCK) ON
				 AMUser.UserID=UAR.ParentUserID
		WHERE um.UserID=@UserID		



		SELECT RM.RequirementID
			,RequirementOpenDate=isnull(rm.ModifiedDate,rm.CreatedDate)
			,RequirementCode=RM.RequirementCode +', '+isnull(JTM.JobTitleText,'')
				+', '+isnull(city.CityName,'')
				+', '+isnull(sm.StateShortName,'')
				--+' '+isnull(zm.ZIPCode,'') 
			,CM.ClientName 
			,isnull(CASE WHEN PositionsOpened = 0 OR PositionsOpened IS NULL
						THEN	Slots-isnull(ts.TotalSubmission,0)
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
			,Owners=STUFF((SELECT ' / '+  UM.DisplayUserName FROM RequirementAssignTxn RAS WITH (NOLOCK) 
			INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=RAS.USERID WHERE ras.IsRequirementAssignedActive=1 AND  RAS.RequirementID = RM.RequirementID FOR XML PATH('')),1,1,'')
			
		from RequirementMaster RM with(nolock)
			inner join JobTitleMaster JTM with(nolock)
				on jtm.jobtitleId=RM.jobtitleID
			inner join ClientMaster CM with(nolock)
				on CM.ClientID=RM.ClientID
			LEFT JOIN RequirementLocation RL with(nolock)
				on RL.RequirementID=RM.RequirementID
			LEFT JOIN AddressMaster AM with(nolock)
				on AM.AddressID=RL.AddressID
			LEFT JOIN ZIPCodeMaster ZM with(nolock)
				on ZM.ZIPCodeID=AM.ZIPCodeID
			LEFT JOIN CityMaster City  with(nolock)
				on City.CityID=zm.CityID
			LEFT JOIN StateMaster SM with(nolock)
				on SM.StateID=City.StateID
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
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

