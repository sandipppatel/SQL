
CREATE FUNCTION [dbo].[Udf_GetActiveHeadCountByDateRange]
  
/*
    CREATED BY	 : SANDIP PATEL
    CREATED ON	 : 07/19/2021
    DESC		 : Get the active head count 
	EXEC [dbo].[Udf_GetActiveHeadCountByDateRange] 5, '2021-01-12'
*/

(
--DECLARE 
@TypeID INT = 0, --5,
@DateColumn DATE = NULL, -- '2021-07-12',
@ClientID INT  = 0
)
RETURNS INT
AS
     BEGIN
         DECLARE @AHCount INT= 0, @StartDate DATE = null, @EndDate DATE = null;


		  IF @TypeID in (1,2)
		 BEGIN
			Select @StartDate= @DateColumn ,
			@EndDate = @DateColumn
		 END 
		 ELSE IF @TypeID  = 3
		 BEGIN
			Select @StartDate= @DateColumn ,
			@EndDate = dateadd(day,7,@DateColumn)
		 END 
		 ELSE IF @TypeID  in (4, 5) 
		 BEGIN
			Select @StartDate= Concat(CAST(DATEPART(YEAR, @DateColumn) as VARCHAR(4)),'-',CAST(DATEPART(MONTH, @DateColumn)  as VARCHAR(4)),'-01'),
			@EndDate =  cast(dateadd(dd,-(DAY(@DateColumn )),DATEADD(mm,1,@DateColumn ))as varchar(50))  
		 END
		 ELSE IF @TypeID  = 6
		 BEGIN
			Select @StartDate= Concat(CAST(DATEPART(YEAR, @DateColumn) as VARCHAR(4)),'-01','-01'),
			@EndDate =  Concat(CAST(DATEPART(YEAR, @DateColumn) as VARCHAR(4)),'-12','-31')
		 END

		 --Select @StartDate,@EndDate

		 --SELECT S.*, E.EmploymentStartDate ,EEDate
		 Select @AHCount = Count(1)
																FROM Selection S WITH (NOLOCK)
																	 INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
																	 INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
																	 INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
																	 INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
																	 INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
																	 INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
																	 INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
																	 LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
																	 INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
																	 LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
																	 LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
																	 LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
																	 LEFT OUTER JOIN
																(
																	SELECT EmploymentOATXNID,
																		   EmploymentExpectedEndDate AS EEDate,
																		   ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
																	FROM EmploymentEnd  WITH (NOLOCK) 
																) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
																			 AND enddate.destrank = 1
																WHERE  
																SS.ActionID = 7
																AND MS.ActionTaken = 7
																AND ((@ClientID = 0  AND CL.ClientID <> 110)
																	OR (@ClientID > 0  AND CL.ClientID = @ClientID))
																AND ClientAccountTypeID = 1
																AND (HSM.HiringStatusID = 2)
																AND (CAST(EEDate AS  DATE) >  @StartDate
																AND CAST(E.EmploymentStartDate AS DATE) <= @EndDate)
																AND EPSD.EmploymentProjectStatusMasterID IN(1)
																 


         RETURN @AHCount;


     END;

GO

