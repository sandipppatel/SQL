

CREATE PROCEDURE [Beta_usp_Maps_GetAll_StateWiseCandidate] 
/*
Author		:	Haresh Kyada
Created ON.	:	31/08/2017
Description :	Candidate count by statewise
Parameter	:	exec [Beta_usp_Maps_GetAll_StateWiseCandidate]
*/
@SourceID int =1
,@CompanyID int=0
as
BEGIN
  BEGIN TRY
		select zm.Latitude,zm.Longitude,cand.CandidateCnt as CandidateID  from ZIPCodeMaster ZM WITH(NOLOCK)
		inner join (
		select sm.StateID,min(ZIPCodeID)as ZIPCodeID from ZIPCodeMaster zm  WITH(NOLOCK)
			inner join CityMaster cm WITH(NOLOCK) on cm.CityID=zm.CityID
			inner join StateMaster sm WITH(NOLOCK) on sm.StateID=cm.StateID and sm.CountryID<>2
		group by sm.StateID
		) zip on zip.ZIPCodeID=zm.ZIPCodeID
		inner join 
		(
			select count(0) as CandidateCnt,StateID
			from CandidateContactTxn C  WITH(NOLOCK) 
			INNER JOIN Beta_vw_AddressDetail CA ON ca.AddressID=c.AddressID
			LEFT JOIN CandidatePortal cp WITH(NOLOCK) ON cp.CandidateID=C.CandidateID
			WHERE C.CompanyID=@CompanyID AND StateID IS NOT NULL  
			AND @sourceID=CASE WHEN cp.PortalNameID=12 THEN 2 ELSE 1 				
				END
			GROUP BY StateID
		
		)cand ON cand.StateID=zip.StateID
		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

