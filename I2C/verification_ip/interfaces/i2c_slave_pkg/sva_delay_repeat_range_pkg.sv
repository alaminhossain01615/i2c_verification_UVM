package sva_delay_repeat_range_pkg;
    //----------------------------------------------------------------
    // ******       DYNAMIC DELAY ##d1 **********
    // Implements     ##[d1] 
    // Application: sq_1 ##0 dynamic_delay(d1) ##0 sq_2;
    sequence dynamic_delay(count);
        int v;
      (count<=0) or ((1, v=count) ##0 (v>0, v=v-1) [*0:$] ##1 v<=0);
    endsequence // dynamic_delay
       
    //----------------------------------------------------------------
    // ******       DYNAMIC DELAY RANGE ##[d1:d2] **********
    // Implements     ##[d1:d2] ##0 a_sequence 
    // for use in consequent 
    // Application:  $rose(a)  |-> dynamic_delay_lohi_sq(d1, d2, q) ;
    sequence dynamic_delay_lohi_sq(d1, d2, sq);
        int v1, vdiff;
          ( (1, v1=d1, vdiff=d2-d1) ##0 dynamic_delay(v1)   ##0     
              (vdiff>=0, vdiff=vdiff - 1)[*1:$] ##0 sq); 
    endsequence

    sequence dynamic_delay_fm_lohi_sq(d1, d2, sq);
            int v1, vdiff;
             first_match( (1, v1=d1, vdiff=d2-d1) ##0 dynamic_delay(v1)   ##0     
                  (vdiff>=0, vdiff=vdiff - 1)[*1:$] ##0 sq); 
    endsequence // dynamic_delay_fm_lohi_sq 

    //----------------------------------------------------------------
    // ******       DYNAMIC REPEAT q_s[*d1] ********** 
    // Implements   a_sequence[*count]
    // Application:  $rose(a)  |-> sq_rpt_simple_count(sq_1, d1)
    sequence sq_rpt_simple_count(sq, count);
        int v=count;
        (1, v=count) ##0 ( v>0 ##0 sq, v=v-1) [*1:$] ##0 v<=0;
    endsequence // sq_rpt_simple_count
    //Note:  "The sequence_expr of a sequential property shall not admit an empty   match (see 16.12.22)." 
  
    //----------------------------------------------------------------
    // ******       DYNAMIC REPEAT RANGE sq_1[*range] ##1 b] **********
    // Implements   a_sequence[*1:range] b_sequence 
    // Application:  $rose(a) |-> sq1_rpt_simple_range_sq2(sq_1, d1,  sq2_2);
    //NOTE: RANGE MUST BE GREATER THAN ZERO !!!!!!
    sequence sq1_rpt_simple_range_sq2(sq1, range,  sq2);
      int v, diff;
      (range>0,  diff=range)  ##0  
      ((diff>0  ##0 sq1, diff=diff-1'b1) [*1:$] ##1 sq2);
    endsequence
     
       
    sequence sq1_rpt_simple_range_fm_sq2(sq1, range,  sq2);
      int v, diff;  
      (range>0,  diff=range)  ##0  
      first_match((diff>0  ##0 sq1, diff=diff-1'b1) [*1:$] ##1 sq2);
    endsequence
 
   
    //----------------------------------------------------------------
    // ******       DYNAMIC REPEAT LO-HI RANGE  **********
    // Implements  a_sequence[*lo:hi] ##1 b_sequence 
    // Application:  $rose(a)|-> sq1_rpt_lohi_sq2(sq_1, d1, d2, sq_2); 
    sequence  sq1_rpt_lohi_sq2(sq1, d1, d2, sq2); 
        int v, diff;
        (1, v=d1-1, diff=d2-d1+1) ##0 
        sq_rpt_simple_count(sq1, v) ##1
        // TBD Ben Srini q1_rpt_simple_range_q2(sq1, diff, sq2);
        sq1_rpt_simple_range_sq2(sq1, diff, sq2);
    endsequence // sq1_rpt_lohi_sq2 
   
endpackage // sva_delay_repeat_range_pkg